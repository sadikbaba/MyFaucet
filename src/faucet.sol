// SPDX-License-Identifier: MIT

pragma solidity ^0.8.19;

////////// @title faucet that will be use for give away
/////// @author   sadik Rabiu
/// @notice this contract is not audited

//error handling
error claimFailed_FaucetEmpty();
error notOwner();
error youHavedClaimed();
error Faucet_empty();
error mustNotBeaddress0();
error contractisPaused();

contract myFaucet {
    // state veriable
    address private owner;
    address private pendingOwner;
    uint64 private constant CLAIMAMOUNT = 2e18;
    bool private _paused = false;

    //this mapping is use to paused and unpaused the contract
    mapping(address => bool) private hasClaimed;

    //event
    event CLAIM(address indexed addr, uint256 _amount);
    event WITHDRAW(address indexed addr, uint256 _amount);
    event TransferOwnership(address indexed currentowner, address indexed _pendingowner);
    event ownershipRenouced(address indexed rowner);

    // this set to onlyOwner to do certain thing

    function _onlyOwner() internal view {
        if (msg.sender != owner) {
            revert notOwner();
        }
    }

    modifier onlyOwner() {
        _onlyOwner();
        _;
    }

    modifier whenNotPaused() {
        _whenNotPaused();
        _;
    }

    function _whenNotPaused() internal view {
        if (_paused) {
            revert contractisPaused();
        }
    }

    ///////////////////////
    constructor() {
        //declered the owner, msg.sender is the owner
        owner = msg.sender;
    }

    function pause() public onlyOwner {
        _paused = true;
    }

    function unpause() public onlyOwner {
        _paused = false;
    }

    function claim() public whenNotPaused returns (bool) {
        //checking if user has claimed

        if (hasClaimed[msg.sender]) {
            revert youHavedClaimed();
        }

        //checking //address this means smart contract address
        if (address(this).balance < CLAIMAMOUNT) {
            revert claimFailed_FaucetEmpty();
        }

        hasClaimed[msg.sender] = true;
        address(this).balance - CLAIMAMOUNT;
        //claiming
        (bool sucess,) = msg.sender.call{value: CLAIMAMOUNT}("");
        require(sucess, "failed");

        emit CLAIM(msg.sender, CLAIMAMOUNT);
        return true;
    }

    //////////////////////////////////////////////////////

    ///     owner can withdraw all in faucet

    ////////////////////////////////////

    function _withdrawaWhatInFaucet() public payable onlyOwner returns (bool) {
        if (address(this).balance <= 0) {
            revert Faucet_empty();
        }

        (bool sucess,) = msg.sender.call{value: address(this).balance}("");

        require(sucess, "withdraw failed");

        emit WITHDRAW(msg.sender, address(this).balance);
        return true;
    }

    function transferOwnership(address nextOwner) public onlyOwner {
        if (nextOwner == address(0)) {
            revert mustNotBeaddress0();
        }

        owner = nextOwner;
        pendingOwner = owner;

        emit TransferOwnership(owner, pendingOwner);
    }

    function renoucedownership() public onlyOwner whenNotPaused {
        owner = address(0);
        emit ownershipRenouced(owner);
    }

    function checkOwner() public view returns (address) {
        return owner;
    }


   fallback() external payable {}
   receive () external payable {}
}
