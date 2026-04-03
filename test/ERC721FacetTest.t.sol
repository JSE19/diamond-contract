

// // SPDX-License-Identifier: UNLICENSED
// pragma solidity ^0.8.0;

// import "../contracts/interfaces/IDiamondCut.sol";
// import "../contracts/facets/DiamondCutFacet.sol";
// import "../contracts/facets/DiamondLoupeFacet.sol";
// import "../contracts/facets/OwnershipFacet.sol";
// import "../contracts/facets/ERC721Facet.sol";
// import "../contracts/facets/SVGFacet.sol";
// import "../contracts/Diamond.sol";

// import "./helpers/DiamondUpgradeHelper.sol";

// contract ERC721FacetTest is DiamondUpgradeHelper {
//     //contract types of facets to be deployed
//     Diamond diamond;
//     DiamondCutFacet dCutFacet;
//     DiamondLoupeFacet dLoupe;
    
//     OwnershipFacet ownerF;
//     ERC721Facet erc721F;
//     SVGFacet svgF;
//     address victor;

//     function setUp() public {
//         dCutFacet = new DiamondCutFacet();
//         diamond = new Diamond(address(this), address(dCutFacet));
//         dLoupe = new DiamondLoupeFacet();
//         ownerF = new OwnershipFacet();
//         erc721F = new ERC721Facet();
//         svgF = new SVGFacet();

        
//         IDiamondCut.FacetCut[] memory cuts = new IDiamondCut.FacetCut[](4);
//         cuts[0] = buildAddCutByName(address(dLoupe), "contracts/facets/DiamondLoupeFacet.sol:DiamondLoupeFacet");
//         cuts[1] = buildAddCutByName(address(ownerF), "contracts/facets/OwnershipFacet.sol:OwnershipFacet");
//         cuts[2] = buildAddCutByName(address(erc721F), "contracts/facets/ERC721Facet.sol:ERC721Facet");
//         cuts[3] = buildAddCutByName(address(svgF), "contracts/facets/SVGFacet.sol:SVGFacet");

        
        
//         executeDiamondCut(IDiamondCut(address(diamond)), cuts, address(0), "");

        
//         DiamondLoupeFacet(address(diamond)).facetAddresses();
//         ERC721Facet(address(diamond)).initialize("Girlie", "GIRL");
//     }

//     function testMinting() public{
//         victor = makeAddr("victor");
//         ERC721Facet(address(diamond)).mint(victor);
//         assertEq(ERC721Facet(address(diamond)).balanceOf(victor), 1);

//         console.log("Owner of token 1:", ERC721Facet(address(diamond)).ownerOf(1));
//         console.log("Balance of Victor:", ERC721Facet(address(diamond)).balanceOf(victor));
//         string memory token_uri = SVGFacet(address(diamond)).tokenURI(1);
//         console.log("Token URI:", token_uri);
//     }
// }
