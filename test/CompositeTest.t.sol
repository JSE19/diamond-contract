// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.0;

import "forge-std/Test.sol";
import "forge-std/console2.sol";
import {Base64} from "lib/openzeppelin-contracts/contracts/utils/Base64.sol";

import "../contracts/Diamond.sol";
import "../contracts/interfaces/IDiamondCut.sol";
import "../contracts/facets/DiamondCutFacet.sol";
import "../contracts/facets/DiamondLoupeFacet.sol";
import "../contracts/facets/OwnershipFacet.sol";
import "../contracts/facets/ERC721Facet.sol";
import "../contracts/facets/ERC20Facet.sol";
import "../contracts/facets/SVGFacet.sol";
import "../contracts/facets/BorrowerFacet.sol";
import "../contracts/facets/MarketPlaceFacet.sol";
import "../contracts/facets/MultiSigFacet.sol";
import "../contracts/facets/StakingNFTFacet.sol";

import "./helpers/DiamondUpgradeHelper.sol";

contract CompositeTest is Test, DiamondUpgradeHelper {
    Diamond diamond;
    DiamondCutFacet dCutFacet;
    DiamondLoupeFacet dLoupe;
    OwnershipFacet ownerF;
    ERC721Facet erc721F;
    ERC20Facet erc20F;
    SVGFacet svgF;
    BorrowerFacet borrowerF;
    MarketplaceFacet marketF;
    MultiSigFacet multisigF;
    StakingFacet stakingF;

    address alice = makeAddr("alice");
    address bob = makeAddr("bob");
    address carol = makeAddr("carol");
    address multisigOwner1 = makeAddr("multisigOwner1");
    address multisigOwner2 = makeAddr("multisigOwner2");
    address multisigOwner3 = makeAddr("multisigOwner3");

    function setUp() public {
        dCutFacet = new DiamondCutFacet();
        diamond = new Diamond(address(this), address(dCutFacet));
        dLoupe = new DiamondLoupeFacet();
        ownerF = new OwnershipFacet();
        erc721F = new ERC721Facet();
        erc20F = new ERC20Facet();
        svgF = new SVGFacet();
        borrowerF = new BorrowerFacet();
        marketF = new MarketplaceFacet();
        multisigF = new MultiSigFacet();
        stakingF = new StakingFacet();

        IDiamondCut.FacetCut[] memory cuts = new IDiamondCut.FacetCut[](7);
        cuts[0] = buildAddCutByName(
            address(dLoupe),
            "contracts/facets/DiamondLoupeFacet.sol:DiamondLoupeFacet"
        );
        cuts[1] = buildAddCutByName(
            address(ownerF),
            "contracts/facets/OwnershipFacet.sol:OwnershipFacet"
        );
        cuts[2] = buildAddCutByName(
            address(erc721F),
            "contracts/facets/ERC721Facet.sol:ERC721Facet"
        );
        cuts[3] = buildAddCutByName(
            address(svgF),
            "contracts/facets/SVGFacet.sol:SVGFacet"
        );
        cuts[4] = buildAddCutByName(
            address(borrowerF),
            "contracts/facets/BorrowerFacet.sol:BorrowerFacet"
        );
        cuts[5] = buildAddCutByName(
            address(marketF),
            "contracts/facets/MarketPlaceFacet.sol:MarketplaceFacet"
        );
        cuts[6] = buildAddCutByName(
            address(multisigF),
            "contracts/facets/MultiSigFacet.sol:MultiSigFacet"
        );

        executeDiamondCut(IDiamondCut(address(diamond)), cuts, address(0), "");

        bytes4[] memory erc20Selectors = new bytes4[](7);
        erc20Selectors[0] = ERC20Facet.name.selector;
        erc20Selectors[1] = ERC20Facet.symbol.selector;
        erc20Selectors[2] = ERC20Facet.decimals.selector;
        erc20Selectors[3] = ERC20Facet.totalSupply.selector;
        erc20Selectors[4] = ERC20Facet.tokenBalanceOf.selector;
        erc20Selectors[5] = ERC20Facet.transfer.selector;
        erc20Selectors[6] = ERC20Facet.mintERC20.selector;

        IDiamondCut.FacetCut[] memory erc20Cuts = new IDiamondCut.FacetCut[](1);
        erc20Cuts[0] = IDiamondCut.FacetCut({
            facetAddress: address(erc20F),
            action: IDiamondCut.FacetCutAction.Add,
            functionSelectors: erc20Selectors
        });
        executeDiamondCut(IDiamondCut(address(diamond)), erc20Cuts, address(0), "");

        IDiamondCut.FacetCut[] memory stakingCuts = buildExtendCutsByName(
            DiamondLoupeFacet(address(diamond)),
            address(stakingF),
            "contracts/facets/StakingNFTFacet.sol:StakingFacet"
        );
        executeDiamondCut(IDiamondCut(address(diamond)), stakingCuts, address(0), "");

        DiamondLoupeFacet(address(diamond)).facetAddresses();
        ERC721Facet(address(diamond)).initialize("Diamond NFT", "DNFT");

        address[] memory owners = new address[](3);
        owners[0] = multisigOwner1;
        owners[1] = multisigOwner2;
        owners[2] = multisigOwner3;
        MultiSigFacet(address(diamond)).initMultiSig(owners, 2);
    }

    function testSVGTokenURIThroughProxy() public {
        ERC721Facet(address(diamond)).mint(alice);

        address owner = ERC721Facet(address(diamond)).ownerOf(1);
        string memory uri = SVGFacet(address(diamond)).tokenURI(1);
        string memory expectedSvg = SVGFacet(address(diamond)).generateSVG(1);
        string memory expectedImage = string(
            abi.encodePacked("data:image/svg+xml;base64,", Base64.encode(bytes(expectedSvg)))
        );
        string memory expectedJson = Base64.encode(
            bytes(
                string(
                    abi.encodePacked(
                        '{"name":"Diamond NFT #1","description":"Onchain NFT generated by Diamond SVG Facet","image":"',
                        expectedImage,
                        '"}'
                    )
                )
            )
        );
        string memory expectedUri = string(
            abi.encodePacked("data:application/json;base64,", expectedJson)
        );

        console2.log("=== NFT DEBUG DATA ===");
        console2.log("Token ID:", uint256(1));
        console2.log("Owner:", owner);
        console2.log("SVG payload:");
        console2.log(expectedSvg);
        console2.log("Token URI:");
        console2.log(uri);
        console2.log("======================");

        assertEq(uri, expectedUri);
        assertTrue(_contains(uri, "data:application/json;base64,"));
    }

    function testBorrowAndRefundThroughProxy() public {
        ERC721Facet(address(diamond)).mint(alice);

        vm.startPrank(alice);
        StakingFacet(address(diamond)).stakeNFT(1);
        vm.warp(block.timestamp + 1);
        StakingFacet(address(diamond)).unstakeNFT(1);
        BorrowerFacet(address(diamond)).listForLending(1, 10 ether, 50 ether, 3 days);
        vm.stopPrank();

        _mintTokensViaMultisig(bob, 100 ether);

        vm.prank(bob);
        BorrowerFacet(address(diamond)).borrowNFT(1);

        assertEq(ERC721Facet(address(diamond)).ownerOf(1), bob);
        assertEq(ERC20Facet(address(diamond)).tokenBalanceOf(bob), 50 ether);
        assertEq(ERC20Facet(address(diamond)).tokenBalanceOf(address(diamond)), 50 ether);

        vm.warp(block.timestamp + 1 days);

        vm.prank(bob);
        BorrowerFacet(address(diamond)).returnNFT(1);

        assertEq(ERC721Facet(address(diamond)).ownerOf(1), alice);
        assertEq(ERC20Facet(address(diamond)).tokenBalanceOf(bob), 100 ether);
        assertEq(ERC20Facet(address(diamond)).tokenBalanceOf(address(diamond)), 0);
    }

    function testMarketplaceListAndBuyThroughProxy() public {
        ERC721Facet(address(diamond)).mint(alice);
        _mintTokensViaMultisig(bob, 80 ether);

        vm.prank(alice);
        MarketplaceFacet(address(diamond)).listNFT(1, 25 ether);

        assertEq(ERC721Facet(address(diamond)).ownerOf(1), address(diamond));
        assertEq(ERC721Facet(address(diamond)).balanceOf(alice), 0);
        assertEq(ERC721Facet(address(diamond)).balanceOf(address(diamond)), 1);

        vm.prank(bob);
        MarketplaceFacet(address(diamond)).buyNFT(1);

        assertEq(ERC721Facet(address(diamond)).ownerOf(1), bob);
        assertEq(ERC20Facet(address(diamond)).tokenBalanceOf(alice), 25 ether);
        assertEq(ERC20Facet(address(diamond)).tokenBalanceOf(bob), 55 ether);
        assertEq(ERC721Facet(address(diamond)).balanceOf(bob), 1);
    }

    function testMultiSigUpdatesRewardRateAndStakingPaysReward() public {
        bytes memory setRewardRateCall = abi.encodeWithSelector(
            StakingFacet.setRewardRate.selector,
            2 ether
        );

        vm.prank(multisigOwner1);
        uint256 txId = MultiSigFacet(address(diamond)).submitTransaction(
            address(diamond),
            0,
            setRewardRateCall
        );

        vm.prank(multisigOwner2);
        MultiSigFacet(address(diamond)).confirmTransaction(txId);

        vm.prank(multisigOwner1);
        MultiSigFacet(address(diamond)).executeTransaction(txId);

        ERC721Facet(address(diamond)).mint(carol);

        vm.prank(carol);
        StakingFacet(address(diamond)).stakeNFT(1);

        vm.warp(block.timestamp + 4);

        vm.prank(carol);
        StakingFacet(address(diamond)).unstakeNFT(1);

        assertEq(ERC721Facet(address(diamond)).ownerOf(1), carol);
        assertEq(ERC20Facet(address(diamond)).tokenBalanceOf(carol), 8 ether);
        assertEq(ERC20Facet(address(diamond)).totalSupply(), 8 ether);
    }

    function _mintTokensViaMultisig(address recipient, uint256 amount) internal {
        bytes memory mintCall = abi.encodeWithSelector(
            ERC20Facet.mintERC20.selector,
            recipient,
            amount
        );

        vm.prank(multisigOwner1);
        uint256 txId = MultiSigFacet(address(diamond)).submitTransaction(
            address(diamond),
            0,
            mintCall
        );

        vm.prank(multisigOwner2);
        MultiSigFacet(address(diamond)).confirmTransaction(txId);

        vm.prank(multisigOwner1);
        MultiSigFacet(address(diamond)).executeTransaction(txId);
    }

    function _contains(string memory whole, string memory part) internal pure returns (bool) {
        return bytes(whole).length >= bytes(part).length && _indexOf(whole, part) != type(uint256).max;
    }

    function _indexOf(string memory whole, string memory part) internal pure returns (uint256) {
        bytes memory wholeBytes = bytes(whole);
        bytes memory partBytes = bytes(part);

        if (partBytes.length == 0) {
            return 0;
        }

        if (partBytes.length > wholeBytes.length) {
            return type(uint256).max;
        }

        for (uint256 i = 0; i <= wholeBytes.length - partBytes.length; i++) {
            bool matchFound = true;
            for (uint256 j = 0; j < partBytes.length; j++) {
                if (wholeBytes[i + j] != partBytes[j]) {
                    matchFound = false;
                    break;
                }
            }
            if (matchFound) {
                return i;
            }
        }

        return type(uint256).max;
    }
}
