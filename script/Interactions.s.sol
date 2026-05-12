// SPDX-License-Identifier: MIT

// to use Fund
// to use withdraw

pragma solidity ^0.8.18;

import {Script, console} from "forge-std/Script.sol";

// DevOps used for identifying the most recently deployed address 
import {DevOpsTools} from "foundry-devops/src/DevOpsTools.sol";      

import {FundMe} from "../src/FundMe.sol";
error NeedAtLeastFiveDollar();

contract FundFundMe is Script {
    uint256 internal constant SEND_VALUE = 1 ether;
    uint256 internal constant FIVE_USD_IN_WEI = 2144900927026180;

    function fundFundMe(address mostRecentDeploy) public {
        uint256 sendValueWei = vm.envUint("SEND_VALUE_WEI");
        if (sendValueWei < FIVE_USD_IN_WEI) {
            revert NeedAtLeastFiveDollar();
        }
        vm.startBroadcast();
        FundMe(payable(mostRecentDeploy)).fund{value: sendValueWei}();
        vm.stopBroadcast();
    }
    function run() external {
        // we need to get most recently deployed contract to interact with
        address mostRecentDeploy = DevOpsTools.get_most_recent_deployment(
            "FundMe",
            block.chainid
        );
        fundFundMe(mostRecentDeploy);
    } 
}

contract WithdrawFundMe is Script {
    function withdrawFundMe(address mostRecentDeploy) public {
        vm.startBroadcast();
        FundMe(payable(mostRecentDeploy)).withdraw();
        vm.stopBroadcast();

    }

    function run() external {
        address mostRecentDeploy = DevOpsTools.get_most_recent_deployment(
            "FundMe",
            block.chainid
        );
        withdrawFundMe(mostRecentDeploy);
    }
}
