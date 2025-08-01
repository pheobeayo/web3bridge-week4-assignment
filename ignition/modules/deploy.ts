// This setup uses Hardhat Ignition to manage smart contract deployments.
// Learn more about it at https://hardhat.org/ignition

import { buildModule } from "@nomicfoundation/hardhat-ignition/modules";



const deployModule = buildModule("deployModule", (m) => {


  const erc20Token = m.contract("ERC20Token", ["MyToken",
    "MTK",
    18,
    1000000], {

  });
  const pointingContract = m.contract("PointingContract" ,[]);
  const prizeClaimContract = m.contract("PrizeClaimContract", [
    '0x3EB2722a15936409E92CEC685a1Ca1a2C00f1a58', "100000000000000000"]);

  return { erc20Token, pointingContract, prizeClaimContract };
});

export default deployModule;

