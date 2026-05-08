// SPDX-License-Identifier: MIT

pragma solidity ^0.8.18;

import {Test, console} from "forge-std/Test.sol";
import {FundMe} from "../../src/FundMe.sol";
import {DeployFundMe} from "../../script/DeployFundMe.s.sol";
import {HelperConfig} from "../../script/HelperConfig.s.sol";
import {AggregatorV3Interface} from "@chainlink/contracts/src/v0.8/shared/interfaces/AggregatorV3Interface.sol";

contract FundMeTest is Test {
    FundMe fundMe;

    address private USER = makeAddr("user");
    uint256 constant SEND_VALUE = 0.1 ether;
    uint256 constant STARTING_BALANCE = 10 ether;

    function setUp() external {
        DeployFundMe deployFundMe = new DeployFundMe();
        fundMe = deployFundMe.run();
        vm.deal(USER, STARTING_BALANCE);
    }

    // FundMe tests
    function testFundFailsWithoutEnoughtEth() public {
        vm.expectRevert();
        fundMe.fund();
    }

    modifier funded() {
        vm.prank(USER);
        fundMe.fund{value: SEND_VALUE}();
        _;
    }

    function testFundUpdatesFundedDataStructure() public funded {
        uint256 amountFunded = fundMe.getAddressToAmountFunded(USER);
        assertEq(amountFunded, SEND_VALUE);
    }

    function testAddsFunderToArrayOfFunders() public funded {
        uint256 indexAddress = fundMe.getFundedIndex(USER);
        address funder = fundMe.getFunded(indexAddress);
        assertEq(funder, USER);
    }

    function testOnlyOwnerCanWithdraw() public funded {
        vm.prank(USER);
        vm.expectRevert();
        fundMe.withdraw();
    }

    function testWithdrawASingleFunder() public funded {
        // Arrange
        uint256 startingOwnerBalance = fundMe.getOwner().balance;
        uint256 startingFundMeBalance = address(fundMe).balance;

        // Act
        vm.prank(fundMe.getOwner());
        fundMe.withdraw();

        // Assert
        uint256 endingOwnerBalance = fundMe.getOwner().balance;
        uint256 endingFundMeBalance = address(fundMe).balance;
        assertEq(endingFundMeBalance, 0);
        assertEq(
            startingFundMeBalance + startingOwnerBalance,
            endingOwnerBalance
        );
    }

    function testWithdrawFromMultipleFunders() public {
        // Arrange
        uint160 numberOfFunders = 7;
        uint160 startingIndexFunder = 1;
        for (uint160 i = startingIndexFunder; i < numberOfFunders; i++) {
            hoax(address(i), SEND_VALUE);
            fundMe.fund{value: SEND_VALUE}();
        }
        uint256 startingOwnerBalance = fundMe.getOwner().balance;
        uint256 startingFundMeBalance = address(fundMe).balance;

        // Act
        vm.prank(fundMe.getOwner());
        fundMe.withdraw();

        // Assert
        uint256 endingOwnerBalance = fundMe.getOwner().balance;
        uint256 endingFundMeBalance = address(fundMe).balance;
        assertEq(endingFundMeBalance, 0);
        assertEq(
            startingFundMeBalance + startingOwnerBalance,
            endingOwnerBalance
        );
    }

    function testMinimumDollarIsFive() public view {
        assertEq(fundMe.getMinimumUsd(), 5e18);
    }

    /*
    function testPriceFeedIsCorrect() public view {
        address usedPriceFeed = address(fundMe.getPriceFeed());
        address expectedPriceFeed = 0x694AA1769357215DE4FAC081bf1f309aDC325306;
        assertEq(usedPriceFeed, expectedPriceFeed);
    }
    */

    function testCheckOwner() public view {
        console.log("Owner is: ", fundMe.getOwner());
        console.log("Sender is: ", msg.sender);
        assertEq(fundMe.getOwner(), msg.sender);
    }

    function testPriceFeedVersion() public view {
        uint256 version = fundMe.getVersion();
        console.log("Version is: ", version);
        assertEq(version, 4);
    }

    //PriceConverter tests

    // HelperConfig tests
    /*
    function testSepoliaPriceFeed() public view {
        address sepoliaPriceFeed = deployFundMe.priceFeed();
        address expectedPriceFeed = 0x694AA1769357215DE4FAC081bf1f309aDC325306;
        assertEq(sepoliaPriceFeed, expectedPriceFeed);
    }

    function testMainnetPriceFeed() public view {
        address mainnetPriceFeed = deployFundMe.priceFeed();
        address expectedPriceFeed = 0x5f4eC3Df9cbd43714FE2740f5E3616155c5b8419;
        assertEq(mainnetPriceFeed, expectedPriceFeed);
    }
    */
    // DeployFundMe tests
}
