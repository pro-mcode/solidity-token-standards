// SPDX-License-Identifier: MIT
pragma solidity ^0.8.33;

/*
    BasicERC20
    ----------
    A beginner-friendly ERC-20 token implementation.

    What this contract includes:
    - Token metadata: name, symbol, decimals
    - Total supply tracking
    - Balance tracking
    - Transfers
    - Approvals
    - Allowances
    - transferFrom
    - Standard ERC-20 events

    Notes:
    - This is for learning purposes.
    - In production, most teams use OpenZeppelin's ERC20 implementation
      instead of writing ERC-20 logic manually.
*/
contract BasicERC20 {
    // =============================================================
    //                         STATE VARIABLES
    // =============================================================

    // The human-readable token name, e.g. "BasicToken"
    string private _name;

    // The token ticker/symbol, e.g. "BST"
    string private _symbol;

    // Number of decimal places the token uses.
    // Example:
    // decimals = 18 means 1 token = 1 * 10^18 smallest units
    uint8 private _decimals;

    // Total number of smallest token units in existence
    uint256 private _totalSupply;

    // Stores each address balance:
    // address => token balance
    mapping(address => uint256) private _balances;

    // Stores allowance amounts:
    // owner => spender => approved amount
    mapping(address => mapping(address => uint256)) private _allowances;

    // =============================================================
    //                             EVENTS
    // =============================================================

    /*
        Emitted whenever tokens move from one address to another.

        from = sender
        to = receiver
        value = amount transferred
    */
    event Transfer(address indexed from, address indexed to, uint256 value);

    /*
        Emitted whenever an owner approves a spender.

        owner = token owner
        spender = approved address
        value = approved amount
    */
    event Approval(address indexed owner, address indexed spender, uint256 value);

    // =============================================================
    //                          CONSTRUCTOR
    // =============================================================

    /*
        The constructor runs once when the contract is deployed.

        We set:
        - name = BasicToken
        - symbol = BST
        - decimals = 8
        - initial supply = 1,000,000,000 smallest units

        Then we mint the whole initial supply to the deployer.
    */
    constructor() {
        _name = "BasicToken";
        _symbol = "BST";
        _decimals = 8;

        // This is the amount in the smallest token unit.
        // Since decimals = 8, this means:
        // 1,000,000,000 smallest units = 10 tokens if you interpret
        // token display using 8 decimals.
        //
        // If you wanted 1,000,000,000 full tokens with 8 decimals,
        // you would use:
        // 1_000_000_000 * 10**8
        uint256 initialSupply = 1_000_000_000 * 10**8;;

        // Mint the initial supply to the contract deployer
        _mint(msg.sender, initialSupply);
    }

    // =============================================================
    //                       READ-ONLY FUNCTIONS
    // =============================================================

    /*
        Returns the token name.
        This is a view function because it only reads state.
    */
    function name() public view returns (string memory) {
        return _name;
    }

    /*
        Returns the token symbol.
    */
    function symbol() public view returns (string memory) {
        return _symbol;
    }

    /*
        Returns the token decimals.
    */
    function decimals() public view returns (uint8) {
        return _decimals;
    }

    /*
        Returns the total token supply in smallest units.
    */
    function totalSupply() public view returns (uint256) {
        return _totalSupply;
    }

    /*
        Returns the balance of a specific address.
    */
    function balanceOf(address owner) public view returns (uint256) {
        return _balances[owner];
    }

    /*
        Returns how much `spender` is still allowed to spend
        from `owner`'s balance.
    */
    function allowance(address owner, address spender) public view returns (uint256) {
        return _allowances[owner][spender];
    }

    // =============================================================
    //                      WRITE FUNCTIONS
    // =============================================================

    /*
        Transfers tokens from msg.sender to `to`.

        Requirements:
        - sender must have enough tokens
        - recipient cannot be the zero address

        Returns:
        - true if successful
    */
    function transfer(address to, uint256 value) public returns (bool) {
        // msg.sender is the address calling this function
        _transfer(msg.sender, to, value);
        return true;
    }

    /*
        Approves `spender` to spend `value` tokens
        on behalf of msg.sender.

        Example:
        - Alice calls approve(Bob, 100)
        - Bob can now use transferFrom(Alice, ..., 100)

        Returns:
        - true if successful
    */
    function approve(address spender, uint256 value) public returns (bool) {
        _approve(msg.sender, spender, value);
        return true;
    }

    /*
        Transfers tokens from `from` to `to`
        using the allowance given to msg.sender.

        Requirements:
        - `from` must have enough balance
        - msg.sender must have enough allowance from `from`

        Returns:
        - true if successful
    */
    function transferFrom(address from, address to, uint256 value) public returns (bool) {
        // Get current allowance that msg.sender has from `from`
        uint256 currentAllowance = _allowances[from][msg.sender];

        // Make sure the spender has enough allowance
        require(currentAllowance >= value, "ERC20: insufficient allowance");

        // Reduce the allowance by the amount spent
        _approve(from, msg.sender, currentAllowance - value);

        // Move the tokens
        _transfer(from, to, value);

        return true;
    }

    // =============================================================
    //                    INTERNAL HELPER FUNCTIONS
    // =============================================================

    /*
        Internal transfer logic shared by transfer and transferFrom.
    */
    function _transfer(address from, address to, uint256 value) internal {
        // Prevent sending from the zero address
        require(from != address(0), "ERC20: transfer from zero address");

        // Prevent sending to the zero address
        require(to != address(0), "ERC20: transfer to zero address");

        // Check sender has enough balance
        require(_balances[from] >= value, "ERC20: insufficient balance");

        // Subtract from sender
        _balances[from] -= value;

        // Add to receiver
        _balances[to] += value;

        // Emit the standard ERC-20 transfer event
        emit Transfer(from, to, value);
    }

    /*
        Internal approval logic shared by approve and transferFrom.
    */
    function _approve(address owner, address spender, uint256 value) internal {
        // Owner cannot be zero address
        require(owner != address(0), "ERC20: approve from zero address");

        // Spender cannot be zero address
        require(spender != address(0), "ERC20: approve to zero address");

        // Save the allowance
        _allowances[owner][spender] = value;

        // Emit the standard approval event
        emit Approval(owner, spender, value);
    }

    /*
        Internal mint function.
        Creates new tokens and assigns them to `account`.

        We only use it in the constructor here.
    */
    function _mint(address account, uint256 value) internal {
        // Cannot mint to the zero address
        require(account != address(0), "ERC20: mint to zero address");

        // Increase total supply
        _totalSupply += value;

        // Increase receiver balance
        _balances[account] += value;

        // Minting is represented as a transfer from address(0)
        emit Transfer(address(0), account, value);
    }
}