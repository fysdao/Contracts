// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.30;

import {OwnableUpgradeable} from "@openzeppelin/contracts-upgradeable/access/OwnableUpgradeable.sol";
import {Initializable} from "@openzeppelin/contracts-upgradeable/proxy/utils/Initializable.sol";

library SafeMath {
    /**
     * @dev Returns the addition of two unsigned integers, reverting on
     * overflow.
     *
     * Counterpart to Solidity's `+` operator.
     *
     * Requirements:
     *
     * - Addition cannot overflow.
     */
    function add(uint256 a, uint256 b) internal pure returns (uint256) {
        uint256 c = a + b;
        require(c >= a, "SafeMath: addition overflow");

        return c;
    }

    /**
     * @dev Returns the subtraction of two unsigned integers, reverting on
     * overflow (when the result is negative).
     *
     * Counterpart to Solidity's `-` operator.
     *
     * Requirements:
     *
     * - Subtraction cannot overflow.
     */
    function sub(uint256 a, uint256 b) internal pure returns (uint256) {
        return sub(a, b, "SafeMath: subtraction overflow");
    }

    /**
     * @dev Returns the subtraction of two unsigned integers, reverting with custom message on
     * overflow (when the result is negative).
     *
     * Counterpart to Solidity's `-` operator.
     *
     * Requirements:
     *
     * - Subtraction cannot overflow.
     */
    function sub(uint256 a, uint256 b, string memory errorMessage) internal pure returns (uint256) {
        require(b <= a, errorMessage);
        uint256 c = a - b;

        return c;
    }

    /**
     * @dev Returns the multiplication of two unsigned integers, reverting on
     * overflow.
     *
     * Counterpart to Solidity's `*` operator.
     *
     * Requirements:
     *
     * - Multiplication cannot overflow.
     */
    function mul(uint256 a, uint256 b) internal pure returns (uint256) {
        // Gas optimization: this is cheaper than requiring 'a' not being zero, but the
        // benefit is lost if 'b' is also tested.
        // See: https://github.com/OpenZeppelin/openzeppelin-contracts/pull/522
        if (a == 0) {
            return 0;
        }

        uint256 c = a * b;
        require(c / a == b, "SafeMath: multiplication overflow");

        return c;
    }

    /**
     * @dev Returns the integer division of two unsigned integers. Reverts on
     * division by zero. The result is rounded towards zero.
     *
     * Counterpart to Solidity's `/` operator. Note: this function uses a
     * `revert` opcode (which leaves remaining gas untouched) while Solidity
     * uses an invalid opcode to revert (consuming all remaining gas).
     *
     * Requirements:
     *
     * - The divisor cannot be zero.
     */
    function div(uint256 a, uint256 b) internal pure returns (uint256) {
        return div(a, b, "SafeMath: division by zero");
    }

    /**
     * @dev Returns the integer division of two unsigned integers. Reverts with custom message on
     * division by zero. The result is rounded towards zero.
     *
     * Counterpart to Solidity's `/` operator. Note: this function uses a
     * `revert` opcode (which leaves remaining gas untouched) while Solidity
     * uses an invalid opcode to revert (consuming all remaining gas).
     *
     * Requirements:
     *
     * - The divisor cannot be zero.
     */
    function div(uint256 a, uint256 b, string memory errorMessage) internal pure returns (uint256) {
        require(b > 0, errorMessage);
        uint256 c = a / b;
        // assert(a == b * c + a % b); // There is no case in which this doesn't hold

        return c;
    }

    /**
     * @dev Returns the remainder of dividing two unsigned integers. (unsigned integer modulo),
     * Reverts when dividing by zero.
     *
     * Counterpart to Solidity's `%` operator. This function uses a `revert`
     * opcode (which leaves remaining gas untouched) while Solidity uses an
     * invalid opcode to revert (consuming all remaining gas).
     *
     * Requirements:
     *
     * - The divisor cannot be zero.
     */
    function mod(uint256 a, uint256 b) internal pure returns (uint256) {
        return mod(a, b, "SafeMath: modulo by zero");
    }

    /**
     * @dev Returns the remainder of dividing two unsigned integers. (unsigned integer modulo),
     * Reverts with custom message when dividing by zero.
     *
     * Counterpart to Solidity's `%` operator. This function uses a `revert`
     * opcode (which leaves remaining gas untouched) while Solidity uses an
     * invalid opcode to revert (consuming all remaining gas).
     *
     * Requirements:
     *
     * - The divisor cannot be zero.
     */
    function mod(uint256 a, uint256 b, string memory errorMessage) internal pure returns (uint256) {
        require(b != 0, errorMessage);
        return a % b;
    }
}

interface IBEP20 {
    function approve(address spender, uint256 amount) external;
    function totalSupply() external view returns (uint256);
    function MAX_SUPPLY() external view returns (uint256);
    function transferFrom(address from, address to, uint amount) external;
    function transfer(address to, uint amount) external;
    function balanceOf(address account) external view returns (uint);
    function decimals() external view returns (uint8);
    function transferOwnership(address newOwner) external;
    function mint(uint256 amount) external ; 

}

interface IStaker {
    function depositForUser(uint256 _pid, address _user, uint256 _amount) external;
    function BYD_POOL_ID() external view returns (uint256);
}

interface ITreasury {
    function getUserEligibleToExchange(address _user) external view returns (bool);
}


contract BydVault is Initializable , OwnableUpgradeable {
     using SafeMath for uint256;
    // byd token Ownership will be here

    struct UserWallet{
        uint256 bydEarned;
        uint256 bydCommission;
        uint256 lastClaimed;
    }

    IBEP20 public BYD;
    uint256 public minWithdrawl;
    uint256 public intervalPeriod;
    bool public canMint;
    address public backendSigner;
    IStaker public Staker;
    ITreasury public Treasury;

    mapping (address => UserWallet) public _userInfo;
    mapping (address => uint256) public _balance;
    mapping (address => bool) public whitelistedContracts;
    mapping(address => bool) public migrated;

    event Deposited(address indexed user, uint256 bydEarned, address from);
    event Withdraw(address indexed user, uint256 amount, uint256 _time);
    event Migrated(address indexed user, uint256 amount, uint256 _time);

    modifier onlyWhitelisted(){
        require(whitelistedContracts[msg.sender],"Caller is not Whitelisted");
        _;
    }

    function initialize() public initializer {
        __Ownable_init(msg.sender);
        minWithdrawl = 1000;
        intervalPeriod = 86400 * 30;
        canMint = true;
        
    }

    function getFeeConfiguration() external view returns (uint256,uint256) {
        return (minWithdrawl, intervalPeriod);
    }

    function setMinConfiguration(uint256 _minWithdrawl, uint256 _intervalPeriod) external onlyOwner {
        minWithdrawl = _minWithdrawl;
        intervalPeriod = _intervalPeriod;
    }

    function setMigrationEnv(address _backendSigner, address _staker, address _treasury,address _byd) external onlyOwner {
        backendSigner = _backendSigner;
        Staker = IStaker(_staker);
        Treasury = ITreasury(_treasury);
        BYD = IBEP20(_byd);
        BYD.approve(address(Staker), 115792089237316195423570985008687907853269984665640564039457584007913129639935);
    }

    function editWhitelist(address _contract, bool _value) external onlyOwner {
        whitelistedContracts[_contract] = _value;
    }

    function changeTokenOwner(address _addr) public onlyOwner {
       BYD.transferOwnership(_addr);
    }

    function getBalance(address userAddr ) external view returns (uint256){
        return (_balance[userAddr]);
    }

    function depositFor(uint256 amount , address _user, uint _type) external onlyWhitelisted {
        // this is just a asset maintance for staking rewards and System - B commission rewards
        if(_type == 1){
            _userInfo[_user].bydEarned += amount;
        }else if(_type == 2){
            _userInfo[_user].bydCommission += amount;
        }
        if(canMint)
            BYD.mint(amount);
       // _balance[_user] += amount;
        // transfer
        BYD.transfer(_user, amount);
    }

    // Ranking pool commission goes to this contract

    function exchangeByd(bool _isIn,uint256 amount) external onlyWhitelisted returns (bool success){
        if(!_isIn){
            // BYD out
            if(canMint){
                BYD.mint(amount);
            }
            BYD.transfer(msg.sender, amount);
        }else{
            // BYD in
            BYD.transferFrom(msg.sender, address(this), amount);
        }
        return true;
    }

    // WE NO LONGER USE WITHDRAW

    // function withdraw(uint256 amount) public {
    //     require(_userInfo[msg.sender].lastClaimed.add(intervalPeriod)<= block.timestamp,"Not enough time has passed");
    //     uint256 _eligibleClaimableAmount = _balance[msg.sender].mul(minWithdrawl).div(10**4);
    //     require(_eligibleClaimableAmount<=amount,"You cannot claim more than the limit !");
    //     _userInfo[msg.sender].lastClaimed = block.timestamp;
    //     _balance[msg.sender] -= amount;
    //     BYD.transfer(msg.sender,amount);
    //     emit Withdraw(msg.sender, amount,_userInfo[msg.sender].lastClaimed);
    // }

    function mintByd(uint256 _amount) internal {
        if(BYD.totalSupply().add(_amount) > BYD.MAX_SUPPLY()){
            canMint = false;
        }else{
            BYD.mint(_amount);
        }
    }

    function setMint(bool _value) external onlyOwner {
        canMint = _value;
    }

    function adminWithdrawl(address _token,uint256 _amount) external onlyOwner {
        IBEP20(_token).transfer(msg.sender,_amount);
    }

    function migrate(bytes memory signature,uint256 _amount) external {
        require(!migrated[msg.sender], "Already migrated");
       require(Treasury.getUserEligibleToExchange(msg.sender),"Not a Valid User !");

        // Verify signature
        require(verify(msg.sender, _amount, signature), "Invalid signature");

        // Mark migrated
        migrated[msg.sender] = true;

        // Mint BYD
        require(canMint,"System Cannot Mint Tokens !");
        BYD.mint(_amount);
        // Deposit to Stake
        Staker.depositForUser(Staker.BYD_POOL_ID(), msg.sender,_amount);

        emit Migrated(msg.sender, _amount, block.timestamp);

    }

    function getMessageHash(
        address _to,
        uint256 _amount
    ) public pure returns (bytes32) {
        return keccak256(abi.encodePacked(_to, _amount));
    }   

    function verify(
        address _to,
        uint256 _amount,
        bytes memory signature
    ) public view returns (bool) {
        bytes32 messageHash = getMessageHash(_to, _amount);
        bytes32 ethSignedMessageHash = getEthSignedMessageHash(messageHash);

        return recoverSigner(ethSignedMessageHash, signature) == backendSigner;
    }

    function getEthSignedMessageHash(bytes32 _messageHash)
        public
        pure
        returns (bytes32)
    {
        return keccak256(
            abi.encodePacked("\x19Ethereum Signed Message:\n32", _messageHash)
        );
    }

    function recoverSigner(
        bytes32 _ethSignedMessageHash,
        bytes memory _signature
    ) public pure returns (address) {
        (bytes32 r, bytes32 s, uint8 v) = splitSignature(_signature);

        return ecrecover(_ethSignedMessageHash, v, r, s);
    }

    function splitSignature(bytes memory sig)
        public
        pure
        returns (bytes32 r, bytes32 s, uint8 v)
    {
        require(sig.length == 65, "invalid signature length");

        assembly {
            // first 32 bytes, after the length prefix
            r := mload(add(sig, 32))
            // second 32 bytes
            s := mload(add(sig, 64))
            // final byte (first byte of the next 32 bytes)
            v := byte(0, mload(add(sig, 96)))
        }
    }



    function depositFromCommission(uint256 amount , address _user, uint _choiceOf60, uint _choiceOf40) external onlyWhitelisted {
        // 0 - claim to wallet
        // 1 - deposit in purchase wallet
        // 2 - restake
        require(amount > 0, "Zero amount");
        _userInfo[_user].bydCommission += amount;
        uint256 _amount60 = amount.mul(60).div(100);
        uint256 _amount40 = amount.mul(40).div(100);
        actionContinues(_user, _choiceOf60, _amount60);
        require(_choiceOf40 > 0, "40% cannot be claimed to wallet");
        actionContinues(_user, _choiceOf40, _amount40);
        
    }

    function actionContinues(address _user, uint _choice, uint256 _amount) internal {
       if(_choice == 0){
                // claim to wallet
                if(canMint)
                    BYD.mint(_amount);
                BYD.transfer(_user, _amount);
            }else if(_choice == 1){
                // deposit in purchase wallet
                if(canMint)
                    BYD.mint(_amount);
                _balance[_user] += _amount;
                emit Deposited(_user,_amount,msg.sender);
            }else if(_choice == 2){
                // restake
                if(canMint)
                    BYD.mint(_amount);
                // Deposit to Stake
                Staker.depositForUser(Staker.BYD_POOL_ID(), _user,_amount);
            }
    }

    function restake(uint256 _amount) public {
        require(_balance[msg.sender] >= _amount,"Restake : amount exceeds balance !");
        Staker.depositForUser(Staker.BYD_POOL_ID(), msg.sender,_amount);
        _balance[msg.sender] = _balance[msg.sender] - _amount;
    }

    function depositFromClaim(uint256 amount , address _user, uint _choice)external onlyWhitelisted{
        // 0 - claim to wallet
        // 1 - deposit in purchase wallet
        // 2 - restake
        require(amount > 0, "Zero amount");
        _userInfo[_user].bydCommission += amount;
        actionContinues(_user, _choice, amount);
    }

}