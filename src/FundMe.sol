// SPDX-License-Identifier: MIT
pragma solidity ^0.8.18;

// Note: The AggregatorV3Interface might be at a different location than what was in the video!
import {AggregatorV3Interface} from "@chainlink/contracts/src/v0.8/shared/interfaces/AggregatorV3Interface.sol";
import {PriceConverter} from "./PriceConvert.sol";

error NotOwner();
error MinimumofFiveUSD();
error NotAbleToWithdraw();

contract FundMe {
    using PriceConverter for uint256;

    // STORAGE VARIABLES
    mapping(address => uint256) private s_addressToAmountFunded;
    address[] private s_funders;

    // Could we make this constant?  /* hint: no! We should make it immutable! */
    address public immutable i_owner;
    uint256 public constant MINIMUM_USD = 5 * 1e18;
    address public immutable i_pricefeed;

    function fund() public payable {
        if (msg.value.getConvertETHToUSD(i_pricefeed) < MINIMUM_USD) {
            revert MinimumofFiveUSD();
        }
        s_addressToAmountFunded[msg.sender] += msg.value;
        s_funders.push(msg.sender);
    }

    function getVersion() external view returns(uint256) {
        return AggregatorV3Interface(i_pricefeed).version();
    }
    function getConversionRate(uint256 amount) external view returns (uint256) {
        return amount.getConvertETHToUSD(i_pricefeed);
    }


    modifier onlyOwner() {
        // require(msg.sender == owner);
        if (msg.sender != i_owner) revert NotOwner();
        _;
    }

    constructor(address _pricefeed) {
        i_owner = msg.sender;
        i_pricefeed = _pricefeed;
    }

    function withdraw() public onlyOwner {
        uint256 funderslength = s_funders.length;       // so, s_funders.length can only be read once rather than in a loop
        for (uint256 i = 0; i < funderslength; i++) {
            address funder = s_funders[i];
            s_addressToAmountFunded[funder] = 0;
        }
        delete s_funders;
    
        // call, only transferable to the deployer of contract
        (bool callSuccess,) = payable(i_owner).call{value: address(this).balance}("");
        if (!callSuccess) {
            revert NotAbleToWithdraw();
        }
    }
    
    fallback() external payable {
        fund();
    }

    receive() external payable {
        fund();
    }

    // Getter functions

    function getAddressToAmountFunded(address funder) external view returns (uint256) {
        return s_addressToAmountFunded[funder];
    }
}

