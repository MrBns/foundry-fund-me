// Get Funds from Users;
// Withdraw Funds
// Set a Minimum Funding value in USD.

// SPDX-License-Identifier: MIT
pragma solidity ^0.8.25;

import {PriceConverter} from "./PriceConverter.sol";
import {AggregatorV3Interface} from "@chainlink/contracts/src/v0.8/shared/interfaces/AggregatorV3Interface.sol";

error FundMe__NotOwner();

contract FundMe {
    // lib
    using PriceConverter for uint256;

    // constant and immutable are directly saved on bytecode.
    // since they don't use any storage slot. they are gas effecient.

    address private immutable I_OWNER;

    uint256 public constant MINIMUM_USD = 5e18;

    address[] private s_funders;
    mapping(address founder => uint256 amountFounded) private _addresToAmountFounded;

    AggregatorV3Interface s_priceFeed;

    constructor(address priceFeed) {
        I_OWNER = msg.sender;
        s_priceFeed = AggregatorV3Interface(priceFeed);
    }

    function fund() public payable {
        require(msg.value.getConversionRate(s_priceFeed) >= MINIMUM_USD, "didn't sent enough ETH.");

        // Saving funders Details;
        s_funders.push(msg.sender);
        _addresToAmountFounded[msg.sender] += msg.value;
    }

    function withdraw() public onlyOwner {
        for (uint256 funderIndex = 0; funderIndex < s_funders.length; funderIndex++) {
            address funder = s_funders[funderIndex];
            _addresToAmountFounded[funder] = 0;
        }

        // reset the funders array;
        s_funders = new address[](0);

        (bool sendSuccess,) = payable(msg.sender).call{value: address(this).balance}("");
        require(sendSuccess, "Failed to send Ether");
    }

    function withdrawCheaper() external onlyOwner {
        uint256 fundersLength = s_funders.length;

        // making fundersMap empty
        for (uint256 i = 0; i < fundersLength; i++) {
            address funder = s_funders[i];
            _addresToAmountFounded[funder] = 0;
        }

        // making funders array empty

        s_funders = new address[](0);

        (bool sendSuccess,) = msg.sender.call{value: address(this).balance}("");
        require(sendSuccess, "FAiled to withdraw ether");
    }

    function getVersion() public view returns (uint256) {
        return s_priceFeed.version();
    }

    modifier onlyOwner() {
        _onlyOwner();
        _;
    }

    function _onlyOwner() internal view {
        if (msg.sender != I_OWNER) {
            revert FundMe__NotOwner();
        }
    }

    receive() external payable {
        fund();
    }

    fallback() external payable {
        fund();
    }

    /**
     * Public Pure/View functions (Getter)
     */

    function getAddressToAmountFunded(address fundingAddress) external view returns (uint256) {
        return _addresToAmountFounded[fundingAddress];
    }

    function getFunders(uint256 index) external view returns (address) {
        return s_funders[index];
    }

    function getOwner() external view returns (address) {
        return I_OWNER;
    }
}
