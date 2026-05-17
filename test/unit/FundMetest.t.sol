// SPDX-License-Identifier: MIT
pragma solidity ^0.8.18;

import {Test} from "forge-std/Test.sol";
import {FundMe, MinimumofFiveUSD, NotOwner} from "../../src/FundMe.sol";
import {MockV3Aggregator} from "../../lib/chainlink-brownie-contracts/contracts/src/v0.8/tests/MockV3Aggregator.sol";
import {AggregatorV3Interface} from "@chainlink/contracts/src/v0.8/shared/interfaces/AggregatorV3Interface.sol";
import {DeployFundMe} from "../../script/DeployFundMe.s.sol";
import {HelperConfig} from "../../script/HelperConfig.s.sol";

contract FundMeTest is Test {
    FundMe internal fundMe;

    address internal USER = makeAddr("user");
    uint256 internal constant SEND_VALUE = 1 ether;
    uint256 internal constant STARTING_BALANCE = 5 ether;
    uint8 internal constant DECIMALS = 8;
    int256 internal constant INITIAL_PRICE = 2000e8; // 1 ETH = $2000
    uint256 public constant SEPOLIA_ID = 11155111;
    uint256 public constant MAINNET_ID = 1;
    uint256 public constant ANVIL_ID = 31337;
    uint256 internal constant WEI_CHECK = 2098680999031180 wei; // 1 ETH = $2000
    uint256 internal GAS_PRICE = 3 wei;
    // Needed so withdraw() can transfer ETH to the test contract (owner).
    receive() external payable {}
    fallback() external payable {}

    function setUp() external {
        DeployFundMe deployFundMe = new DeployFundMe();
        fundMe = deployFundMe.run();
        vm.deal(USER, STARTING_BALANCE);
    }

    function testMinimumUSD() public {
        assertEq(fundMe.MINIMUM_USD(), 5 * 1e18);
    }

    function testFundRevertsIfLessThanMinimum() external {
        vm.prank(USER);
        vm.expectRevert(MinimumofFiveUSD.selector);
        fundMe.fund{value: WEI_CHECK}(); //
    }

    function testOnlyOwnerCanWithdraw() external {
        vm.prank(USER);
        vm.expectRevert(NotOwner.selector);
        fundMe.withdraw();
    }

    function testWithdrawSingleFunder() external {
        vm.prank(USER);
        fundMe.fund{value: SEND_VALUE}();

        address owner = fundMe.i_owner();
        uint256 ownerStartingBalance = owner.balance;
        uint256 contractStartingBalance = address(fundMe).balance;
        vm.prank(owner);
        fundMe.withdraw();

        assertEq(address(fundMe).balance, 0);
        assertEq(owner.balance, ownerStartingBalance + contractStartingBalance);
    }

    function testWithdrawWithMultipleFunders() external {
        uint160 numberOfFunders = 5;
        for (uint160 i = 1; i <= numberOfFunders; i++) {
            address funder = address(i);
            vm.deal(funder, SEND_VALUE);
            vm.prank(funder);
            fundMe.fund{value: SEND_VALUE}();
        }

        address owner = fundMe.i_owner();
        uint256 ownerStartingBalance = owner.balance;
        uint256 contractStartingBalance = address(fundMe).balance;

        vm.prank(owner);
        fundMe.withdraw();

        assertEq(address(fundMe).balance, 0);
        assertEq(owner.balance, ownerStartingBalance + contractStartingBalance);
    }

    function testLiveChainlinkPriceFeed() external {
        HelperConfig helperConfig = new HelperConfig();
        (address pricefeed) = helperConfig.activeNetworkConfig();
        FundMe liveFundMe = new FundMe(pricefeed);

        (, int256 answer,,,) = AggregatorV3Interface(liveFundMe.i_pricefeed()).latestRoundData();
        assertGt(answer, 0);
        assertEq(liveFundMe.i_pricefeed(), pricefeed);
    }

    function testgetAmonuntFunder() external {
        HelperConfig helperConfig = new HelperConfig();

        (address pricefeed) = helperConfig.activeNetworkConfig();
        FundMe liveFundMe = new FundMe(pricefeed);
        vm.deal(USER, SEND_VALUE); //gives the fake address fake ether

        vm.prank(USER); //begins a new Tx

        liveFundMe.fund{value: SEND_VALUE}();

        assertEq(liveFundMe.getAddressToAmountFunded(USER), SEND_VALUE);
    }

    function testChainLinkFeedVersionOnAnvil() external {
        if (block.chainid != ANVIL_ID) {
            return;
        }

        HelperConfig helperConfig = new HelperConfig();
        (address pricefeed) = helperConfig.activeNetworkConfig();
        FundMe liveFundMe = new FundMe(pricefeed);

        uint256 version = liveFundMe.getVersion();
        assertEq(version, 4, "MockV3Aggregator version should be 4 on Anvil");
    }

    function testChainLinkFeedVersionOnForks() external {
        if (block.chainid != SEPOLIA_ID && block.chainid != MAINNET_ID) {
            return;
        }

        HelperConfig helperConfig = new HelperConfig();
        (address pricefeed) = helperConfig.activeNetworkConfig();
        FundMe liveFundMe = new FundMe(pricefeed);

        uint256 version = liveFundMe.getVersion();
        assertGt(version, 1, "Live feed version should be greater than 1");
    }

    function testConvertETHToUSD() external {
        HelperConfig helperConfig = new HelperConfig();

        (address pricefeed) = helperConfig.activeNetworkConfig();

        FundMe liveFundMe = new FundMe(pricefeed);

        (, int256 answer,,,) = AggregatorV3Interface(pricefeed).latestRoundData();
        uint256 expected = uint256(answer) * 1e10; // scaled to 18 decimals

        // if you expose a public wrapper in FundMe:
        assertApproxEqAbs(liveFundMe.getConversionRate(1 ether), expected, 2e18);
    }

    function testActiveNetworkConfig() external {
        HelperConfig helperConfig = new HelperConfig();
        (address pricefeed) = helperConfig.activeNetworkConfig();

        FundMe liveFundMe = new FundMe(pricefeed);

        assertEq(liveFundMe.i_pricefeed(), pricefeed);
    }

    function testgetSepoliaETHConfig() external {
        HelperConfig helperConfig = new HelperConfig();
        HelperConfig.NetworkConfig memory sepoliaConfig = helperConfig.getSepoliaETHConfig(); // does the work of converting the struct HelperConfig to address

        address pricefeed = sepoliaConfig.pricefeed;

        FundMe liveFundMe = new FundMe(pricefeed);

        assertEq(liveFundMe.i_pricefeed(), pricefeed);
    }

    function testgetMainnetETHConfig() external {
        HelperConfig helperConfig = new HelperConfig();
        HelperConfig.NetworkConfig memory mainnetConfig = helperConfig.getMainnetETHConfig();
        address pricefeed = mainnetConfig.pricefeed;

        FundMe liveFundMe = new FundMe(pricefeed);

        assertEq(liveFundMe.i_pricefeed(), pricefeed);
    }

    function testgetZkSyncSepoETHConfig() external {
        HelperConfig helperConfig = new HelperConfig();
        HelperConfig.NetworkConfig memory ZkSyncSepoConfig = helperConfig.getZkSyncSepoETHConfig();
        address pricefeed = ZkSyncSepoConfig.pricefeed;

        FundMe liveFundMe = new FundMe(pricefeed);

        assertEq(liveFundMe.i_pricefeed(), pricefeed);
    }

    function testgetZkSyncETHConfig() external {
        HelperConfig helperConfig = new HelperConfig();
        HelperConfig.NetworkConfig memory ZkSyncConfig = helperConfig.getZkSyncETHConfig();
        address pricefeed = ZkSyncConfig.pricefeed;

        FundMe liveFundMe = new FundMe(pricefeed);

        assertEq(liveFundMe.i_pricefeed(), pricefeed);
    }
}
