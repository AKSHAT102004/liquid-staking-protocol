// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@openzeppelin/contracts/utils/ReentrancyGuard.sol";
import "@openzeppelin/contracts-upgradeable/proxy/utils/Initializable.sol";
import "@openzeppelin/contracts-upgradeable/proxy/utils/UUPSUpgradeable.sol";
import "./LiquidStakingToken.sol";

contract StakingContract is
    Initializable,
    ReentrancyGuard,
    UUPSUpgradeable
{


    /// @notice The LST ERC20 token contract.
    LiquidStakingToken public lstToken;

    uint256 public totalPooledETH;

    /// @notice Minimum stake to avoid precision dust attacks.
    uint256 public constant MIN_STAKE = 0.001 ether;

    /// @notice Scale factor used in exchange-rate calculations (prevents rounding to zero).
    uint256 private constant PRECISION = 1e18;

    address public owner;

    modifier onlyOwner() {
        require(msg.sender == owner, "Not owner");
        _;
    }

    event Staked(address indexed user, uint256 ethAmount, uint256 lstMinted);
    event Unstaked(address indexed user, uint256 lstBurned, uint256 ethReturned);
    event RewardsAdded(address indexed operator, uint256 amount);
    event ExchangeRateSnapshot(uint256 rate, uint256 totalPooledETH, uint256 totalLSTSupply);

    error BelowMinimumStake(uint256 sent, uint256 minimum);
    error ZeroLSTAmount();
    error InsufficientLSTBalance(uint256 have, uint256 want);
    error InsufficientPoolETH(uint256 have, uint256 want);
    error ZeroReward();
    error ETHTransferFailed();
    error InvalidAddress();


    /// @custom:oz-upgrades-unsafe-allow constructor
    constructor() {
        _disableInitializers();
    }

    function initialize(address _admin, address _lstToken) external initializer {
        if (_admin == address(0) || _lstToken == address(0)) revert InvalidAddress();
        owner = _admin;
        lstToken = LiquidStakingToken(_lstToken);
        totalPooledETH = 0;
    }

    function stake() external payable nonReentrant {
        uint256 ethAmount = msg.value;

        if (ethAmount < MIN_STAKE) revert BelowMinimumStake(ethAmount, MIN_STAKE);

        uint256 lstToMint = _ethToLST(ethAmount);
        totalPooledETH += ethAmount;

        lstToken.mint(msg.sender, lstToMint);

        emit Staked(msg.sender, ethAmount, lstToMint);
        _emitRateSnapshot();
    }

    function unstake(uint256 _lstAmount) external nonReentrant {
        if (_lstAmount == 0) revert ZeroLSTAmount();

        uint256 userBalance = lstToken.balanceOf(msg.sender);
        if (userBalance < _lstAmount)
            revert InsufficientLSTBalance(userBalance, _lstAmount);

        uint256 ethToReturn = _lstToETH(_lstAmount);
        if (address(this).balance < ethToReturn)
            revert InsufficientPoolETH(address(this).balance, ethToReturn);

        totalPooledETH -= ethToReturn;

        lstToken.burn(msg.sender, _lstAmount);

        (bool success, ) = payable(msg.sender).call{value: ethToReturn}("");
        if (!success) revert ETHTransferFailed();

        emit Unstaked(msg.sender, _lstAmount, ethToReturn);
        _emitRateSnapshot();
    }

    function addRewards() external payable virtual onlyOwner {
        if (msg.value == 0) revert ZeroReward();

        totalPooledETH += msg.value;

        emit RewardsAdded(msg.sender, msg.value);
        _emitRateSnapshot();
    }

    function exchangeRate() public view returns (uint256) {
        uint256 totalLST = lstToken.totalSupply();
        if (totalLST == 0) return PRECISION; // 1:1 initial rate
        return (totalPooledETH * PRECISION) / totalLST;
    }

    function _ethToLST(uint256 _ethAmount) internal view returns (uint256) {
        uint256 totalLST = lstToken.totalSupply();
        if (totalLST == 0 || totalPooledETH == 0) {
            return _ethAmount;
        }
        return (_ethAmount * totalLST) / totalPooledETH;
    }

 
    function _lstToETH(uint256 _lstAmount) internal view returns (uint256) {
        uint256 totalLST = lstToken.totalSupply();
        if (totalLST == 0) return 0;
        return (_lstAmount * totalPooledETH) / totalLST;
    }

    function _emitRateSnapshot() internal {
        emit ExchangeRateSnapshot(
            exchangeRate(),
            totalPooledETH,
            lstToken.totalSupply()
        );
    }

    function _authorizeUpgrade(address newImplementation)
        internal
        override
        onlyOwner
    {}


    receive() external payable {
        if (msg.value > 0) {
            totalPooledETH += msg.value;
            emit RewardsAdded(msg.sender, msg.value);
        }
    }
}
