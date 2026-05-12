// SPDX-License-Identifier: MIT
pragma solidity ^0.8.18;

import {Test, console} from "forge-std/Test.sol";
import {FundMe, MinimumofFiveUSD, NotOwner} from "../../src/FundMe.sol";
import {MockV3Aggregator} from "../../lib/chainlink-brownie-contracts/contracts/src/v0.8/tests/MockV3Aggregator.sol";
import {AggregatorV3Interface} from "@chainlink/contracts/src/v0.8/shared/interfaces/AggregatorV3Interface.sol";
import {DeployFundMe} from "../../script/DeployFundMe.s.sol";
import {HelperConfig} from "../../script/HelperConfig.s.sol";
import {DevOpsTools} from "foundry-devops/src/DevOpsTools.sol";
import {FundFundMe, WithdrawFundMe} from "../../script/Interactions.s.sol";

contract FundMeInt is Test {
    FundMe internal fundMe;

    address internal USER = makeAddr("user");
    uint256 internal constant SEND_VALUE = 1 ether;
    uint8 internal constant DECIMALS = 8;
    int256 internal constant INITIAL_PRICE = 2000e8; // 1 ETH = $2000
    uint256 internal constant STARTING_BALANCE = 5 ether;
    uint256 internal constant WEI_CHECK= 2098680999031180 wei; // 1 ETH = $2000
    uint256 internal GAS_PRICE = 3 wei;
    // Needed so withdraw() can transfer ETH to the test contract (owner).
    receive() external payable {}
    fallback() external payable{}

    function setUp() external {
        DeployFundMe deployfundme = new DeployFundMe();
        fundMe = deployfundme.run();
        vm.deal(USER, SEND_VALUE);

    }

    function testUsersCanFundInteractions() external {
        FundFundMe fundfundme = new FundFundMe();
        fundfundme.fundFundMe(address(fundMe));
        assertGt(address(fundMe).balance, 0);
    }

    function testRecentDeployerCanWithdrawInteractions() external {
        // Test if Users can fund Contract
        FundFundMe fundScript = new FundFundMe();
        fundScript.fundFundMe(address(fundMe));
        assertGt(address(fundMe).balance, 0);

        // Test if only the contract deployer can withdraw
        WithdrawFundMe withdrawScript = new WithdrawFundMe();
        withdrawScript.withdrawFundMe(address(fundMe));

        assertEq(address(fundMe).balance, 0);
    }

    

}