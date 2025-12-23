// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "https://github.com/OpenZeppelin/openzeppelin-contracts/blob/v5.0.2/contracts/token/ERC20/ERC20.sol";
import "https://github.com/OpenZeppelin/openzeppelin-contracts/blob/v5.0.2/contracts/access/Ownable.sol";

contract FeeToken is ERC20, Ownable {
    // fee in basis points (BPS): 100 = 1%, 1000 = 10%
    uint256 public feeBps;
    address public feeRecipient;

    error FeeTooHigh();
    error ZeroRecipient();

    constructor(
        string memory name_,
        string memory symbol_,
        uint256 initialSupply,
        uint256 feeBps_,
        address feeRecipient_
    ) ERC20(name_, symbol_) Ownable(msg.sender) {
        if (feeRecipient_ == address(0)) revert ZeroRecipient();
        if (feeBps_ > 1000) revert FeeTooHigh(); // max 10%
        feeBps = feeBps_;
        feeRecipient = feeRecipient_;
        _mint(msg.sender, initialSupply);
    }

    function setFee(uint256 newFeeBps) external onlyOwner {
        if (newFeeBps > 1000) revert FeeTooHigh();
        feeBps = newFeeBps;
    }

    function setFeeRecipient(address newRecipient) external onlyOwner {
        if (newRecipient == address(0)) revert ZeroRecipient();
        feeRecipient = newRecipient;
    }

    function _update(address from, address to, uint256 value) internal override {
        // mint/burn transfers without fee
        if (from == address(0) || to == address(0) || feeBps == 0) {
            super._update(from, to, value);
            return;
        }

        uint256 fee = (value * feeBps) / 10_000;
        uint256 net = value - fee;

        // take fee
        if (fee > 0) {
            super._update(from, feeRecipient, fee);
        }
        // send net
        super._update(from, to, net);
    }
}
