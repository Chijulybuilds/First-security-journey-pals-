//SPDX-License-Identifier: MIT

pragma solidity ^0.8.18;

import {Script} from "forge-std/Script.sol";
import {MockV3Aggregator} from "../lib/chainlink-brownie-contracts/contracts/src/v0.8/tests/MockV3Aggregator.sol";

contract HelperConfig is Script {

    // The goal is if we are on a getAnvilConfig, then deploy mocks
    // else use the existing address to get live data for that chain

    uint8 public constant DECIMALS = 8;
    int256 public constant INITIAL_PRICE = 2000e8;
    uint256 public constant SEPOLIA_ID = 11155111;
    uint256 public constant MAINNET_ID = 1;
    uint256 public constant ANVIL_ID = 31337;
    uint256 public constant ZKSYNC_SEPOLIA_ID = 300;
    uint256 public constant ZKSYNC_MAINNET_ID = 324;

    struct NetworkConfig {
        address pricefeed;
    }

    NetworkConfig public activeNetworkConfig;

    constructor () {
        if (block.chainid == SEPOLIA_ID) {
            activeNetworkConfig = getSepoliaETHConfig();
        } else if (block.chainid == MAINNET_ID) {
            activeNetworkConfig = getMainnetETHConfig();
        } else if (block.chainid == ANVIL_ID) {
            activeNetworkConfig = getAnvilETHConfig();
        } else if (block.chainid == ZKSYNC_SEPOLIA_ID) {
            activeNetworkConfig = getZkSyncSepoETHConfig();
        } else if (block.chainid == ZKSYNC_MAINNET_ID) {
            activeNetworkConfig = getZkSyncETHConfig();
        }
    }

    function getSepoliaETHConfig() public pure returns (NetworkConfig memory) {
        NetworkConfig memory sepoliaconfig = NetworkConfig({
            pricefeed: 0x694AA1769357215DE4FAC081bf1f309aDC325306});
        return sepoliaconfig;  
    }

    function getMainnetETHConfig() public pure returns (NetworkConfig memory) {
        NetworkConfig memory mainnetconfig = NetworkConfig({
            pricefeed: 0x5f4eC3Df9cbd43714FE2740f5E3616155c5b8419});
        return mainnetconfig;
    }

    function getZkSyncSepoETHConfig() public pure returns (NetworkConfig memory) {
        NetworkConfig memory zksyncSepoconfig = NetworkConfig({
            pricefeed: 0xfEefF7c3fB57d18C5C6Cdd71e45D2D0b4F9377bF});
        return zksyncSepoconfig;
    }

    function getZkSyncETHConfig() public pure returns (NetworkConfig memory) {
        NetworkConfig memory zksyncConfig = NetworkConfig({
            pricefeed: 0x6D41d1dc818112880b40e26BD6FD347E41008eDA});
        return zksyncConfig;
    }

    function getAnvilETHConfig() public returns (NetworkConfig memory) {

            // we Deploy
            // then use the mock price feed 
        if (activeNetworkConfig.pricefeed != address(0)) {
            return activeNetworkConfig;
        }

        vm.startBroadcast();
        MockV3Aggregator mockpriceFeed = new MockV3Aggregator(DECIMALS, INITIAL_PRICE);
        vm.stopBroadcast();

        NetworkConfig memory anvilconfig = NetworkConfig({pricefeed: address(mockpriceFeed)});
        return anvilconfig;
    }
}