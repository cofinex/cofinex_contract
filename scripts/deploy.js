async function main() {
  const [deployer] = await ethers.getSigners();

  console.log("Deploying contracts with the account:", deployer.address);
  const accountBalance = await deployer.provider.getBalance(deployer.address);
  console.log("Account balance:", accountBalance.toString());

  const Token = await ethers.getContractFactory("Cofinex"); //Replace with name of your smart contract
  const token = await Token.deploy("0x2a5189c9a7E8C7aEfAC86f7c87893b789394C461");

  console.log("Token address:", token);
  console.log("Token address:", token.address);
}

main()
  .then(() => process.exit(0))
  .catch((error) => {
    console.error(error);
    process.exit(1);
  });