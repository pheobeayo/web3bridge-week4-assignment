//SPDX--License-Identifier: MIT
pragma solidity ^0.8.28;


contract PointingContract{
     address public owner;

     mapping(address => uint256) private points;


    event PointAdded(address indexed user, uint256 newTotal);
    event EtherDeposited(address indexed from, uint256 amount);
    event EtherWithdrawn(address indexed to, uint256 amount);

    modifier onlyOwner() {
        require(msg.sender == owner, "Only owner can call this function");
        _;
    }

    constructor() {
        owner = msg.sender;
    }

    function addPoint() external {
        points[msg.sender] += 1;
        emit PointAdded(msg.sender, points[msg.sender]);
    }

    function getPoints(address user) external view returns (uint256) {
        return points[user];
    }

    function depositEther() external payable {
        require(msg.value > 0, "Must send some ether");
        emit EtherDeposited(msg.sender, msg.value);
    }

function getContractBalance() external view returns (uint256) {
        return address(this).balance;
    }

    function withdrawEther(uint256 amount) external onlyOwner {
        require(amount <= address(this).balance, "Insufficient contract balance");
        payable(owner).transfer(amount);
        emit EtherWithdrawn(owner, amount);
    }

receive() external payable {
        emit EtherDeposited(msg.sender, msg.value);
    }

    fallback() external payable {
        emit EtherDeposited(msg.sender, msg.value);
    }
}