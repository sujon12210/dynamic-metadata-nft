// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@openzeppelin/contracts/token/ERC721/extensions/ERC721URIStorage.sol";
import "@chainlink/contracts/src/v0.8/automation/AutomationCompatible.sol";

/**
 * @title EvolvingNFT
 * @dev An NFT that changes its metadata URI based on a time interval using Chainlink Automation.
 */
contract EvolvingNFT is ERC721URIStorage, AutomationCompatibleInterface {
    uint256 public tokenCounter;
    uint256 public lastTimeStamp;
    uint256 public interval;

    // Metadata URIs for different stages of evolution
    string[] public evolutionStates = [
        "ipfs://QmExampleStage1",
        "ipfs://QmExampleStage2",
        "ipfs://QmExampleStage3"
    ];

    constructor(uint256 _updateInterval) ERC721("Evolutionary Flower", "FLOW") {
        interval = _updateInterval;
        lastTimeStamp = block.timestamp;
        tokenCounter = 0;
    }

    function mintNFT(address recipient) public {
        uint256 newItemId = tokenCounter;
        _safeMint(recipient, newItemId);
        _setTokenURI(newItemId, evolutionStates[0]);
        tokenCounter++;
    }

    /**
     * @dev Chainlink Automation check function.
     */
    function checkUpkeep(bytes calldata) external view override returns (bool upkeepNeeded, bytes memory) {
        upkeepNeeded = (block.timestamp - lastTimeStamp) > interval;
    }

    /**
     * @dev Chainlink Automation perform function.
     */
    function performUpkeep(bytes calldata) external override {
        if ((block.timestamp - lastTimeStamp) > interval) {
            lastTimeStamp = block.timestamp;
            evolveNFT(0); // For demo, we evolve token ID 0
        }
    }

    function evolveNFT(uint256 tokenId) public {
        // Logic to cycle through evolutionStates
        _setTokenURI(tokenId, evolutionStates[1]);
    }
}
