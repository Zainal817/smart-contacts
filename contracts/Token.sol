// SPDX-License-Identifier: MIT
pragma solidity ^0.7.0;

import "./IERC20.sol";
import "./SafeMath.sol";

contract Token is IERC20 {
    using SafeMath for uint256;

    string public name = "Test token";  // Lowercase 't'
    string public symbol = "TEST";
    uint8 public decimals = 18;
    uint256 public totalSupply;

    mapping(address => uint256) public balances;
    mapping(address => mapping(address => uint256)) public allowances;

    mapping(address => uint256) public withdrawableDividends;
    address[] public tokenHolders;

    // Events
    event Mint(address indexed to, uint256 amount);
    event Burn(address indexed from, uint256 amount);
    event DividendRecorded(uint256 amount);
    event DividendWithdrawn(address indexed account, uint256 amount);
    event Transfer(address indexed from, address indexed to, uint256 value);

    // ERC-20 Methods Implementation
    function balanceOf(address account) public view override returns (uint256) {
        return balances[account];
    }

    function transfer(address recipient, uint256 amount) public override returns (bool) {
        require(balances[msg.sender] >= amount, "ERC20: transfer amount exceeds balance");
        balances[msg.sender] = balances[msg.sender].sub(amount);
        balances[recipient] = balances[recipient].add(amount);
        
        // Add recipient to tokenHolders list if they have a non-zero balance and are not in the list
        if (balances[recipient] > 0 && !isTokenHolder(recipient)) {
            tokenHolders.push(recipient);
        }

        // Remove sender from tokenHolders if balance is now zero
        if (balances[msg.sender] == 0 && isTokenHolder(msg.sender)) {
            removeTokenHolder(msg.sender);
        }

        emit Transfer(msg.sender, recipient, amount);
        return true;
    }

    function approve(address spender, uint256 amount) public override returns (bool) {
        allowances[msg.sender][spender] = amount;
        return true;
    }

    function transferFrom(address sender, address recipient, uint256 amount) public override returns (bool) {
        require(allowances[sender][msg.sender] >= amount, "ERC20: transfer amount exceeds allowance");
        allowances[sender][msg.sender] = allowances[sender][msg.sender].sub(amount);
        
        balances[sender] = balances[sender].sub(amount);
        balances[recipient] = balances[recipient].add(amount);

        // Add recipient to tokenHolders list if they have a non-zero balance and are not in the list
        if (balances[recipient] > 0 && !isTokenHolder(recipient)) {
            tokenHolders.push(recipient);
        }

        // Remove sender from tokenHolders if balance is now zero
        if (balances[sender] == 0 && isTokenHolder(sender)) {
            removeTokenHolder(sender);
        }

        emit Transfer(sender, recipient, amount);
        return true;
    }

    function allowance(address owner, address spender) public view override returns (uint256) {
        return allowances[owner][spender];
    }

    // Mintable Token Methods
    function mint() external payable {
        require(msg.value > 0, "Token: Must send ETH to mint tokens");
        
        uint256 mintAmount = msg.value;
        totalSupply = totalSupply.add(mintAmount);
        balances[msg.sender] = balances[msg.sender].add(mintAmount);
        
        // Add sender to tokenHolders list if they are not already in it
        if (balances[msg.sender] == mintAmount && !isTokenHolder(msg.sender)) {
            tokenHolders.push(msg.sender);
        }

        emit Mint(msg.sender, mintAmount);
    }

    // Burnable Token Methods
    function burn(address payable dest) external {
        uint256 burnAmount = balances[msg.sender];
        require(burnAmount > 0, "Token: No tokens to burn");

        balances[msg.sender] = 0;
        totalSupply = totalSupply.sub(burnAmount);

        // Remove sender from tokenHolders list if balance is zero
        if (isTokenHolder(msg.sender)) {
            removeTokenHolder(msg.sender);
        }

        dest.transfer(burnAmount);

        emit Burn(msg.sender, burnAmount);
    }

    // Dividend Methods
    function recordDividend() external payable {
        require(msg.value > 0, "Token: Dividend must be non-zero");
        uint256 totalTokens = totalSupply;

        for (uint256 i = 0; i < tokenHolders.length; i++) {
            address holder = tokenHolders[i];
            uint256 holderBalance = balances[holder];
            uint256 holderDividend = msg.value.mul(holderBalance).div(totalTokens);

            withdrawableDividends[holder] = withdrawableDividends[holder].add(holderDividend);
        }
        
        emit DividendRecorded(msg.value);
    }

    function getWithdrawableDividend(address payee) external view returns (uint256) {
        return withdrawableDividends[payee];
    }

    function withdrawDividend(address payable dest) external {
        uint256 amount = withdrawableDividends[msg.sender];
        require(amount > 0, "Token: No dividends to withdraw");

        withdrawableDividends[msg.sender] = 0;
        dest.transfer(amount);

        emit DividendWithdrawn(msg.sender, amount);
    }

    // Token Holder Management
    function getNumTokenHolders() external view returns (uint256) {
        return tokenHolders.length;
    }

    function getTokenHolder(uint256 index) external view returns (address) {
        require(index > 0 && index <= tokenHolders.length, "Token: Index out of bounds");
        return tokenHolders[index - 1];
    }

    // Helper function to check if an address is already a token holder
    function isTokenHolder(address account) internal view returns (bool) {
        for (uint256 i = 0; i < tokenHolders.length; i++) {
            if (tokenHolders[i] == account) {
                return true;
            }
        }
        return false;
    }

    // Helper function to remove token holder from the list
    function removeTokenHolder(address account) internal {
        uint256 length = tokenHolders.length;
        for (uint256 i = 0; i < length; i++) {
            if (tokenHolders[i] == account) {
                tokenHolders[i] = tokenHolders[length - 1];
                tokenHolders.pop();
                break;
            }
        }
    }
}
