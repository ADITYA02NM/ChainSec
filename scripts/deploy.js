const hre = require("hardhat");

async function main() {
  const [deployer] = await hre.ethers.getSigners();
  console.log("Deploying with:", deployer.address);

  // Deploy SimpleToken (1M supply)
  const Token = await hre.ethers.getContractFactory("SimpleToken");
  const token = await Token.deploy(1000000);
  await token.waitForDeployment();
  const tokenAddr = await token.getAddress();
  console.log("SimpleToken:", tokenAddr);

  // Deploy FlashLoanVulnerable (needs token address)
  const FlashLoan = await hre.ethers.getContractFactory("FlashLoanVulnerable");
  const fl = await FlashLoan.deploy(tokenAddr);
  await fl.waitForDeployment();
  console.log("FlashLoan:", await fl.getAddress());

  // Deploy ReentrancyVulnerable
  const Reentrancy = await hre.ethers.getContractFactory("ReentrancyVulnerable");
  const re = await Reentrancy.deploy();
  await re.waitForDeployment();
  console.log("Reentrancy:", await re.getAddress());

  // Deploy OverflowVulnerable
  const Overflow = await hre.ethers.getContractFactory("OverflowVulnerable");
  const ov = await Overflow.deploy();
  await ov.waitForDeployment();
  console.log("Overflow:", await ov.getAddress());

  // Deploy AccessControlVulnerable
  const Access = await hre.ethers.getContractFactory("AccessControlVulnerable");
  const ac = await Access.deploy();
  await ac.waitForDeployment();
  console.log("AccessControl:", await ac.getAddress());

  // Fund Reentrancy with 100 ETH (from deployer)
  await deployer.sendTransaction({
    to: await re.getAddress(),
    value: hre.ethers.parseEther("100"),
  });
  console.log("Funded Reentrancy with 100 ETH");

  console.log("\n=== All contracts deployed ===");
  console.log("RPC: http://127.0.0.1:8545");
}

main().catch((e) => {
  console.error(e);
  process.exitCode = 1;
});
