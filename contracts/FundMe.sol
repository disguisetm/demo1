// SPDX-License-Identifier: GPL-3.0

pragma solidity ^0.8.7;
import {AggregatorV3Interface} from "@chainlink/contracts@1.5.0/src/v0.8/shared/interfaces/AggregatorV3Interface.sol";

contract FundMe {
    mapping (address => uint256) public fundersToAmount;
    uint256 constant MINIMUM_VALUE = 100 * 10 ** 18;// wei
    AggregatorV3Interface internal dataFeed;
    uint256 constant TARGET = 1000 * 10 ** 18;
    address public owner;
    // 开始时间
    uint256 deploymentTimestamp;
    // 锁定时长
    uint256 lockTime;

    address erc20Addr;

    bool public getFundSuccess = false;

    constructor(uint256 _lockTime) {
        // sepolis testnet
        dataFeed = AggregatorV3Interface(0x694AA1769357215DE4FAC081bf1f309aDC325306);
        owner = msg.sender;
        deploymentTimestamp = block.timestamp;
        lockTime = _lockTime;
    }

    function fund() external payable {
        require(convertEthToUsd(msg.value) >= MINIMUM_VALUE, "send more eth");
        require(block.timestamp < deploymentTimestamp + lockTime, "window is closed");
        fundersToAmount[msg.sender] = msg.value;
    }

    function getChainlinkDataFeedLatestAnswer() public view returns (int256) {
    // prettier-ignore
    (
      /* uint80 roundId */
      ,
      int256 answer,
      /*uint256 startedAt*/
      ,
      /*uint256 updatedAt*/
      ,
      /*uint80 answeredInRound*/
    ) = dataFeed.latestRoundData();
    return answer;
  }

  function convertEthToUsd(uint256 ethAmount) internal view  returns(uint256) {
    uint256 ethPrice = uint256(getChainlinkDataFeedLatestAnswer());
    return ethAmount * ethPrice / (10 ** 8);
  }

  function transferOwnership(address newOnwer) public onlyOwner {
    owner = newOnwer;
  }

  function getFund() external windowClosed onlyOwner {
    require(convertEthToUsd(address(this).balance) >= TARGET, "Target is not reached");
    // transfer 
    // payable (msg.sender).transfer(address(this).balance);

    // send
    // bool success = payable (msg.sender).send(address(this).balance);
    // require(success, "tx failed");

    // call
    bool success;
    (success, ) = payable (msg.sender).call{value: address(this).balance}("");
    require(success, "transfer tx failed");
    fundersToAmount[msg.sender] = 0;
    getFundSuccess = true;
  }

  function refund() external windowClosed {
    require(convertEthToUsd(address(this).balance) < TARGET, "Target is reached");
    require(fundersToAmount[msg.sender] != 0, "there is not fund for you");
    bool success;
    (success, ) = payable (msg.sender).call{value: fundersToAmount[msg.sender]}("");
    require(success, "transfer tx failed");
    fundersToAmount[msg.sender] = 0;
  }

  function setFunderToAmount(address funder, uint256 amountToUpdate) external {
    require(msg.sender == erc20Addr, "you do not have permission to call this function");
    fundersToAmount[funder] = amountToUpdate;
  }

  function setErc20Addr(address _erc20Addr) public onlyOwner {
    erc20Addr = _erc20Addr;
  }
  modifier windowClosed() {
    require(block.timestamp >= deploymentTimestamp + lockTime, "window is not closed");
    _;
  }

  modifier onlyOwner() {
    require(msg.sender == owner, "this function can only be called owner");
    _;
  }
}