// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Test} from "forge-std/Test.sol";
import {ERC1967Proxy} from "@openzeppelin/contracts/proxy/ERC1967/ERC1967Proxy.sol";

import {StakingContract} from "../src/StakingContract.sol";
import {StakingContractV2} from "../src/StakingContractV2.sol";
import {LiquidStakingToken} from "../src/LiquidStakingToken.sol";

contract LiquidStakingTest is Test {
    StakingContract public staking;
    LiquidStakingToken public lst;

    address public admin = makeAddr("admin");
    address public alice = makeAddr("alice");

    uint256 constant PRECISION = 1e18;

    function setUp() public {
        vm.deal(alice, 100 ether);
        vm.deal(admin, 100 ether);

        // Deploy LST
        LiquidStakingToken lstImpl = new LiquidStakingToken();
        bytes memory lstInit = abi.encodeWithSelector(
            LiquidStakingToken.initialize.selector,
            admin
        );
        ERC1967Proxy lstProxy = new ERC1967Proxy(address(lstImpl), lstInit);
        lst = LiquidStakingToken(address(lstProxy));

        // Deploy Staking
        StakingContract stakingImpl = new StakingContract();
        bytes memory stakingInit = abi.encodeWithSelector(
            StakingContract.initialize.selector,
            admin,
            address(lst)
        );
        ERC1967Proxy stakingProxy = new ERC1967Proxy(
            address(stakingImpl),
            stakingInit
        );
        staking = StakingContract(payable(address(stakingProxy)));

        // Give staking contract mint rights
        vm.prank(admin);
        lst.transferOwnership(address(staking));
    }


    function test_InitialState() public view {
        assertEq(staking.totalPooledETH(), 0);
        assertEq(staking.exchangeRate(), PRECISION);
    }

    function test_Stake() public {
        vm.prank(alice);
        staking.stake{value: 1 ether}();

        assertEq(lst.balanceOf(alice), 1 ether);
        assertEq(staking.totalPooledETH(), 1 ether);
    }


    function test_AddRewards_IncreasesRate() public {
        vm.prank(alice);
        staking.stake{value: 10 ether}();

        uint256 rateBefore = staking.exchangeRate();

        vm.prank(admin);
        staking.addRewards{value: 10 ether}();

        assertGt(staking.exchangeRate(), rateBefore);
    }


    function test_Unstake_ReturnsMoreAfterRewards() public {
        vm.prank(alice);
        staking.stake{value: 10 ether}();

        vm.prank(admin);
        staking.addRewards{value: 10 ether}();

        uint256 ethBefore = alice.balance;
        uint256 lstBalance = lst.balanceOf(alice);

        vm.prank(alice);
        staking.unstake(lstBalance);

        // Should receive 20 ETH
        assertEq(alice.balance - ethBefore, 20 ether);
    }


    function test_StakeBelowMinimumReverts() public {
        vm.prank(alice);
        vm.expectRevert();
        staking.stake{value: 0}();
    }


    function test_UpgradeToV2() public {
        vm.prank(alice);
        staking.stake{value: 10 ether}();

        uint256 pooledBefore = staking.totalPooledETH();

        StakingContractV2 v2Impl = new StakingContractV2();

        vm.prank(admin);
        staking.upgradeToAndCall(
            address(v2Impl),
            abi.encodeWithSelector(
                StakingContractV2.initializeV2.selector,
                200
            )
        );

        StakingContractV2 v2 = StakingContractV2(payable(address(staking)));

        assertEq(v2.totalPooledETH(), pooledBefore);
        assertEq(v2.protocolFeeBps(), 200);
    }
}