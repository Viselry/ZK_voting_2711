import { HardhatRuntimeEnvironment } from "hardhat/types";
import { DeployFunction } from "hardhat-deploy/types";

const deployYourVotingContract: DeployFunction = async function (hre: HardhatRuntimeEnvironment) {
  const { deployer } = await hre.getNamedAccounts();
  const { deploy } = hre.deployments;

  // 1. Deploy Verifier (Tên contract trong file Verifier.sol là UltraVerifier)
  const verifier = await deploy("UltraVerifier", {
    from: deployer,
    log: true,
    autoMine: true,
  });

  // 2. Deploy Poseidon
  const poseidon3 = await deploy("PoseidonT3", {
    from: deployer,
    log: true,
    autoMine: true,
  });

  // 3. Deploy LeanIMT (liên kết với Poseidon)
  const leanIMT = await deploy("LeanIMT", {
    from: deployer,
    log: true,
    autoMine: true,
    libraries: {
      PoseidonT3: poseidon3.address,
    },
  });

  // Địa chỉ ví Owner (bạn có thể thay bằng ví của bạn nếu muốn)
  const ownerAddress = "0x3309Fa6b459F79d4Bf11D85C08148393B738b023";

  // 4. Deploy Voting Contract
  await deploy("Voting", {
    from: deployer,
    // Truyền địa chỉ Verifier vừa deploy vào constructor
    args: [ownerAddress, verifier.address, "Should we build zk apps?"],
    log: true,
    autoMine: true,
    libraries: {
      LeanIMT: leanIMT.address,
    },
  });
};

export default deployYourVotingContract;
deployYourVotingContract.tags = ["YourVotingContract"];
