// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

interface IERC20 {
    function totalSupply() external view returns (uint256);
    function balanceOf(address account) external view returns (uint256);
    function transfer(address to, uint256 amount) external returns (bool);
    function allowance(address owner, address spender) external view returns (uint256);
    function approve(address spender, uint256 amount) external returns (bool);
    function transferFrom(address from, address to, uint256 amount) external returns (bool);
    event Transfer(address indexed from, address indexed to, uint256 value);
    event Approval(address indexed owner, address indexed spender, uint256 value);
}

contract SimpleToken is IERC20 {
    string public name = "VulnToken";
    string public symbol = "VTKN";
    uint8 public decimals = 18;
    uint256 public totalSupply;
    mapping(address => uint256) private _balances;
    mapping(address => mapping(address => uint256)) private _allowances;
    mapping(uint256 => string) public tokenFlags;

    constructor(uint256 initialSupply) {
        totalSupply = initialSupply * 10 ** uint256(decimals);
        _balances[msg.sender] = totalSupply;
        emit Transfer(address(0), msg.sender, totalSupply);
        tokenFlags[0] = "FLAG{token_hacker}";
        tokenFlags[1] = "FLAG{token_drainer}";
    }

    function getTokenFlag(uint256 _index) external view returns (string memory) {
        require(_index <= 1, "Invalid flag index");
        if (_index == 1) {
            require(_balances[msg.sender] == 0, "Still have tokens");
        }
        return tokenFlags[_index];
    }

    function balanceOf(address account) external view override returns (uint256) {
        return _balances[account];
    }

    function transfer(address to, uint256 amount) external override returns (bool) {
        _balances[msg.sender] -= amount;
        _balances[to] += amount;
        emit Transfer(msg.sender, to, amount);
        return true;
    }

    function approve(address spender, uint256 amount) external override returns (bool) {
        _allowances[msg.sender][spender] = amount;
        emit Approval(msg.sender, spender, amount);
        return true;
    }

    function transferFrom(address from, address to, uint256 amount) external override returns (bool) {
        _balances[from] -= amount;
        _balances[to] += amount;
        emit Transfer(from, to, amount);
        return true;
    }

    function allowance(address _owner, address spender) external view override returns (uint256) {
        return _allowances[_owner][spender];
    }
}

contract FlashLoanVulnerable {
    SimpleToken public token;
    uint256 public reserveRatio;
    uint256 public totalDeposits;
    uint256 public initialPrice;
    mapping(address => uint256) public deposits;
    mapping(uint256 => string) public flags;

    constructor(address _token) {
        token = SimpleToken(_token);
        reserveRatio = 150;
        flags[0] = "FLAG{flash_borrower}";
        flags[1] = "FLAG{oracle_manipulator}";
    }

    function getFlag(uint256 _index) external view returns (string memory) {
        require(_index <= 1, "Invalid flag index");
        if (_index == 1) {
            require(initialPrice > 0 && getPrice() != initialPrice, "Oracle not manipulated");
        }
        return flags[_index];
    }

    function deposit(uint256 _amount) external {
        IERC20(address(token)).transferFrom(msg.sender, address(this), _amount);
        deposits[msg.sender] += _amount;
        totalDeposits += _amount;
        if (initialPrice == 0 && totalDeposits > 0) {
            initialPrice = getPrice();
        }
    }

    function getPrice() public view returns (uint256) {
        uint256 tokenBal = IERC20(address(token)).balanceOf(address(this));
        return (totalDeposits * 1e18) / (tokenBal + 1);
    }

    function borrow(uint256 _amount) external {
        uint256 priceBefore = getPrice();
        IERC20(address(token)).transfer(msg.sender, _amount);
        require(getPrice() == priceBefore, "Oracle price changed!");
    }
}
