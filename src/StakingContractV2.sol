// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "./StakingContract.sol";


contract StakingContractV2 is StakingContract {


    /// @notice Fee taken on rewards, in basis points (100 = 1%).
    uint256 public protocolFeeBps;

    /// @notice Accumulated protocol fees available for withdrawal.
    uint256 public accumulatedFees;

    event ProtocolFeeSet(uint256 newFeeBps);
    event ProtocolFeeWithdrawn(address indexed to, uint256 amount);

    error FeeTooHigh(uint256 bps);
    error NoFeesToWithdraw();


    function initializeV2(uint256 _feeBps) external reinitializer(2) {
        if (_feeBps > 1000) revert FeeTooHigh(_feeBps); // Max 10%
        protocolFeeBps = _feeBps;
    }

    function addRewards() external payable override onlyOwner {
        if (msg.value == 0) revert ZeroReward();

        uint256 fee = (msg.value * protocolFeeBps) / 10_000;
        uint256 netReward = msg.value - fee;

        accumulatedFees += fee;
        totalPooledETH += netReward;

        emit RewardsAdded(msg.sender, netReward);
    }


    function setProtocolFee(uint256 _feeBps) external onlyOwner {
        if (_feeBps > 1000) revert FeeTooHigh(_feeBps);
        protocolFeeBps = _feeBps;
        emit ProtocolFeeSet(_feeBps);
    }

    function withdrawFees(address _to) external onlyOwner nonReentrant {
        if (accumulatedFees == 0) revert NoFeesToWithdraw();
        if (_to == address(0)) revert InvalidAddress();

        uint256 amount = accumulatedFees;
        accumulatedFees = 0;

        (bool success, ) = payable(_to).call{value: amount}("");
        if (!success) revert ETHTransferFailed();

        emit ProtocolFeeWithdrawn(_to, amount);
    }
}
