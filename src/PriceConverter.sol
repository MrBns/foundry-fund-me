// SPDX-License-Identifier: MIT
pragma solidity ^0.8.30;

import {AggregatorV3Interface} from "@chainlink/contracts/src/v0.8/shared/interfaces/AggregatorV3Interface.sol";

library PriceConverter {
    function getPrice(AggregatorV3Interface priceFeed) public view returns (uint256) {
        (, int256 answer,,,) = priceFeed.latestRoundData();

        // decimals
        uint8 decimals = priceFeed.decimals();

        // Scale the answer to 18 decimals
        uint256 result = uint256(answer) * (10 ** (18 - uint256(decimals)));
        return result;
    }

    function getConversionRate(uint256 ethAmount, AggregatorV3Interface priceFeed) public view returns (uint256) {
        uint256 ethPrice = getPrice(priceFeed);
        uint256 ethAmountInUsd = uint256(ethAmount * ethPrice) / 1e18;

        return ethAmountInUsd;
    }
}
