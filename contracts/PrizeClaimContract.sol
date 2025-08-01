//SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

interface IPointingContract {
    function getPoints(address user) external view returns (uint256);
}

contract PrizeClaimContract {
    
    IPointingContract public pointingContract;
    
    address public owner;
    uint256 public constant MIN_POINTS_FOR_PRIZE = 50;
    uint256 public prizeAmount;
    mapping(address => bool) public hasClaimed;
    
    event PrizeClaimed(address indexed user, uint256 points, uint256 etherAmount);
    event PrizeAmountUpdated(uint256 oldAmount, uint256 newAmount);
    event EtherDeposited(address indexed from, uint256 amount);
    event EtherWithdrawn(address indexed to, uint256 amount); 
    
    modifier onlyOwner() {
        require(msg.sender == owner, "Only owner can call this function");
        _;
    }
    
    
    constructor(address _pointingContract, uint256 _prizeAmount) {
        pointingContract = IPointingContract(_pointingContract);
        owner = msg.sender;
        prizeAmount = _prizeAmount;
    }
   
    function claimPrize() external returns (string memory) {
        require(!hasClaimed[msg.sender], "Prize already claimed!");
        uint256 userPoints = pointingContract.getPoints(msg.sender);
        require(userPoints >= MIN_POINTS_FOR_PRIZE, "Not enough points to claim prize.");
        require(address(this).balance >= prizeAmount, "Contract has insufficient Ether for prize");
        hasClaimed[msg.sender] = true;
       
        payable(msg.sender).transfer(prizeAmount);
       
        emit PrizeClaimed(msg.sender, userPoints, prizeAmount);
       
        return "You have claimed your prize!";
    }
   
    
    function canClaimPrize(address user) external view returns (bool) {
        uint256 userPoints = pointingContract.getPoints(user);
        return userPoints >= MIN_POINTS_FOR_PRIZE &&
               !hasClaimed[user] &&
               address(this).balance >= prizeAmount;
    }
    
    function getUserPoints(address user) external view returns (uint256) {
        return pointingContract.getPoints(user);
    }
     
    function setPrizeAmount(uint256 _newPrizeAmount) external onlyOwner {
        uint256 oldAmount = prizeAmount;
        prizeAmount = _newPrizeAmount;
        emit PrizeAmountUpdated(oldAmount, _newPrizeAmount);
    }
    
    function depositEther() external payable {
        require(msg.value > 0, "Must send some Ether");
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
    
    function getPrizeAmountInEther() external view returns (uint256) {
        return prizeAmount / 1 ether;
    }
    
    receive() external payable {
        emit EtherDeposited(msg.sender, msg.value);
    }
    
    fallback() external payable {
        emit EtherDeposited(msg.sender, msg.value);
    }
}