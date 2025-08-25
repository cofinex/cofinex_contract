// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@openzeppelin/contracts/token/ERC20/ERC20.sol";
import "@openzeppelin/contracts/token/ERC20/extensions/ERC20Burnable.sol";
import "@openzeppelin/contracts/token/ERC20/extensions/ERC20Pausable.sol";
import "@openzeppelin/contracts/access/Ownable.sol";
import "@openzeppelin/contracts/token/ERC20/extensions/ERC20Permit.sol";

/**
 * @title Cofinex (CNX) Token
 * @author Cofinex Team
 * @notice CNX is an ERC-20 token with advanced features including burning, pausing,
 * ownership controls, and gasless approvals (ERC-2612).
 *
 * @dev This contract inherits from multiple OpenZeppelin contracts:
 * - ERC20: Standard ERC-20 functionality
 * - ERC20Burnable: Token burning capabilities
 * - ERC20Pausable: Emergency pause functionality
 * - Ownable: Single owner access control
 * - ERC20Permit: Gasless approval functionality (EIP-2612)
 *
 * Key Features:
 * - Fixed total supply of 500,000,000 CNX tokens
 * - Owner can pause/unpause all token transfers for emergency situations
 * - Token burning reduces total supply permanently
 * - Gasless approvals using signatures
 * - Standard ERC-20 compliance
 *
 * Security Considerations:
 * - Uses OpenZeppelin battle-tested contracts
 * - Includes reentrancy protection through OpenZeppelin
 * - Owner controls are centralized - in production deployment the Owner is transfered to a multi sig wallet (safe.global)
 * - Pause functionality provides emergency stop capability
 *
 * @custom:security-contact security@cofinex.com
 */
contract Cofinex is ERC20, ERC20Burnable, ERC20Pausable, Ownable, ERC20Permit {
    /**
     * @notice Constructor that initializes the CNX token
     * @dev Sets up the token with:
     * - Name: "Cofinex"
     * - Symbol: "CNX"
     * - Initial owner: provided address
     * - Total supply: 500,000,000 CNX tokens minted to deployer
     * - Permit domain: "Cofinex" for gasless approvals
     *
     * @param initialOwner The address that will own the contract initially.
     *                    This address will have the ability to pause/unpause
     *                    transfers and transfer ownership.
     *
     * @custom:emits Transfer (from: address(0), to: msg.sender, value: 500000000 * 10**18)
     * @custom:emits OwnershipTransferred (previousOwner: address(0), newOwner: initialOwner)
     */
    constructor(address initialOwner)
        ERC20("Cofinex", "CNX")
        Ownable(initialOwner)
        ERC20Permit("Cofinex")
    {
        _mint(msg.sender, 500000000 * 10 ** decimals());
    }

    /**
     * @notice Pauses all token transfers
     * @dev This function can only be called by the contract owner.
     * When paused, all transfer, transferFrom, burn, and burnFrom operations will be blocked.
     * This is an emergency function to halt all token operations in case of critical issues.
     *
     * Use cases:
     * - Security vulnerability discovered
     * - Major protocol upgrade needed
     * - Regulatory compliance requirements
     *
     * @custom:emits Paused(account: msg.sender)
     * @custom:requires msg.sender must be the contract owner
     * @custom:effects All token transfers become impossible until unpause() is called
     */
    function pause() public onlyOwner {
        _pause();
    }

    /**
     * @notice Resumes all token transfers
     * @dev This function can only be called by the contract owner.
     * This reverses the pause() function and allows normal token operations to resume.
     *
     * @custom:emits Unpaused(account: msg.sender)
     * @custom:requires msg.sender must be the contract owner
     * @custom:effects All token transfers become possible again
     */
    function unpause() public onlyOwner {
        _unpause();
    }

    // The following functions are overrides required by Solidity.

    /**
     * @notice Internal function that handles all token transfers
     * @dev This function overrides both ERC20._update and ERC20Pausable._update.
     * It ensures that:
     * 1. Standard ERC-20 transfer logic is executed
     * 2. Pause functionality is respected
     * 3. All inherited behaviors are properly combined
     *
     * This override is required because both ERC20 and ERC20Pausable define _update.
     * The function resolution order ensures pause checks happen before transfer execution.
     *
     * @param from The address sending the tokens
     * @param to The address receiving the tokens
     * @param value The amount of tokens to transfer
     *
     * @custom:emits Transfer(from, to, value) - emitted by ERC20._update
     * @custom:requires Contract must not be paused (checked by ERC20Pausable)
     * @custom:requires from must have sufficient balance (checked by ERC20)
     * @custom:requires to must not be zero address (checked by ERC20)
     */
    function _update(address from, address to, uint256 value)
        internal
        override(ERC20, ERC20Pausable)
    {
        super._update(from, to, value);
    }
}
