// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Script, console2} from "forge-std/Script.sol";
import {StakingContractV2} from "../../src/StakingContractV2.sol";
import {StakingContract} from "../../src/StakingContract.sol";


contract UpgradeToV2 is Script {
    function run() external {
        address stakingProxy = vm.envAddress("STAKING_PROXY");
        uint256 initialFeeBps = 200; 

        console2.log("Upgrading StakingContract at proxy:", stakingProxy);

        vm.startBroadcast();

        StakingContractV2 v2Impl = new StakingContractV2();
        console2.log("V2 Implementation deployed:", address(v2Impl));

        bytes memory initData = abi.encodeWithSelector(
            StakingContractV2.initializeV2.selector,
            initialFeeBps
        );

        StakingContract(payable(stakingProxy)).upgradeToAndCall(
            address(v2Impl),
            initData
        );

        vm.stopBroadcast();

        StakingContractV2 v2 = StakingContractV2(payable(stakingProxy));
        require(v2.protocolFeeBps() == initialFeeBps, "Fee not set");
        console2.log("Upgrade successful. Protocol fee:", v2.protocolFeeBps(), "bps");
    }
}
