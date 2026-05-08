// SPDX-License-Identifier: MIT

// 1. DEploy mocks when we are on a local avil chain
// 2. Keep track of contract addrese across different chains

pragma solidity ^0.8.18;

import {Script} from "forge-std/Script.sol";
import {MockV3Aggregator} from "../test/mocks/MockV3Aggregator.sol";

contract HelperConfig is Script {
    // If we are on a local anvil chain, we want to deploy mocks
    // Otherwise, grab the existing address from the live network
    NetworkConfig private activeNetworkConfig;
    uint8 private constant DECIMALS = 8;
    int256 private constant INITIAL_PRICE = 2000e8;
    uint32 private constant SEPOLIA_CHAIN_ID = 11155111;
    uint8 private constant MAINNET_CHAIN_ID = 1;

    struct NetworkConfig {
        address priceFeed; // ETH/USD price feed address
    }

    constructor() {
        if (block.chainid == SEPOLIA_CHAIN_ID) {
            activeNetworkConfig = getSepoliaPriceFeed();
        } else if (block.chainid == MAINNET_CHAIN_ID) {
            activeNetworkConfig = getMainnetPriceFeed();
        } else {
            activeNetworkConfig = getOrCreateAnvilEthConfig();
        }
    }

    function getSepoliaPriceFeed() public pure returns (NetworkConfig memory) {
        NetworkConfig memory sepoliaPriceFeed = NetworkConfig({
            priceFeed: 0x694AA1769357215DE4FAC081bf1f309aDC325306
        });
        return sepoliaPriceFeed;
    }

    function getMainnetPriceFeed() public pure returns (NetworkConfig memory) {
        NetworkConfig memory mainnetPriceFeed = NetworkConfig({
            priceFeed: 0x5f4eC3Df9cbd43714FE2740f5E3616155c5b8419
        });
        return mainnetPriceFeed;
    }

    function getOrCreateAnvilEthConfig() public returns (NetworkConfig memory) {
        // price feed address from Anvil
        // 1. Deploy the mocks
        // 2. Copy the price feed address
        if (activeNetworkConfig.priceFeed != address(0)) {
            return activeNetworkConfig;
        }

        vm.startBroadcast();
        MockV3Aggregator mockPriceFeed = new MockV3Aggregator(
            DECIMALS,
            INITIAL_PRICE
        );
        vm.stopBroadcast();
        NetworkConfig memory anvilPriceFeed = NetworkConfig({
            priceFeed: address(mockPriceFeed)
        });
        return anvilPriceFeed;
    }

    /*
     * Getter functions
     */
    function getActiveNetworkConfig()
        external
        view
        returns (NetworkConfig memory)
    {
        return activeNetworkConfig;
    }
}
