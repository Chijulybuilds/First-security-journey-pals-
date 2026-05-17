// SPDX-License-Identifier: MIT

pragma solidity ^0.8.0;

import {AggregatorV3Interface} from "@chainlink/contracts/src/v0.8/shared/interfaces/AggregatorV3Interface.sol";

library PriceConverter {
    function ethPrice(address pricefeed) internal view returns (uint256) {
        (, int256 answer,,,) = AggregatorV3Interface(pricefeed).latestRoundData();
        return uint256(answer) * 1e10;
    }

    // Backward-compatible alias in case older call sites still use getPrice(...)
    function getPrice(address pricefeed) internal view returns (uint256) {
        return ethPrice(pricefeed);
    }

    function getConvertETHToUSD(uint256 amount, address pricefeed) internal view returns (uint256) {
        uint256 price = ethPrice(pricefeed);
        return (amount * price) / 1e18;
    }
}
