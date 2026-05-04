// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Script, console2} from "forge-std/Script.sol";
import {ERC1967Proxy} from "@openzeppelin/contracts/proxy/ERC1967/ERC1967Proxy.sol";
import {StakingContract} from "../../src/StakingContract.sol";
import {LiquidStakingToken} from "../../src/LiquidStakingToken.sol";


contract DeployLiquidStaking is Script {
    function run()
        external
        returns (
            address lstProxy,
            address lstImpl,
            address stakingProxy,
            address stakingImpl
        )
    {
        address deployer = msg.sender;
        console2.log("Deployer:", deployer);

        vm.startBroadcast();

        LiquidStakingToken lstImplementation = new LiquidStakingToken();
        lstImpl = address(lstImplementation);
        console2.log("LST Implementation:", lstImpl);

        bytes memory lstInitData = abi.encodeWithSelector(
            LiquidStakingToken.initialize.selector,
            deployer
        );
        ERC1967Proxy lstProxyContract = new ERC1967Proxy(lstImpl, lstInitData);
        lstProxy = address(lstProxyContract);
        console2.log("LST Proxy:", lstProxy);

        StakingContract stakingImplementation = new StakingContract();
        stakingImpl = address(stakingImplementation);
        console2.log("Staking Implementation:", stakingImpl);

        bytes memory stakingInitData = abi.encodeWithSelector(
            StakingContract.initialize.selector,
            deployer,   
            lstProxy   
        );
        ERC1967Proxy stakingProxyContract = new ERC1967Proxy(
            stakingImpl,
            stakingInitData
        );
        stakingProxy = address(stakingProxyContract);
        console2.log("Staking Proxy:", stakingProxy);

        LiquidStakingToken(lstProxy).transferOwnership(stakingProxy);
        console2.log("LST ownership transferred to StakingContract proxy.");

        vm.stopBroadcast();

        LiquidStakingToken lst = LiquidStakingToken(lstProxy);
        StakingContract staking = StakingContract(payable(stakingProxy));

        require(lst.owner() == stakingProxy, "LST owner mismatch");
        require(
            address(staking.lstToken()) == lstProxy,
            "Staking lstToken mismatch"
        );

        console2.log("=== Deployment Successful ===");
        console2.log("LST Token (proxy):     ", lstProxy);
        console2.log("StakingContract (proxy):", stakingProxy);
        console2.log("Exchange rate (initial):", staking.exchangeRate());
    }
}
