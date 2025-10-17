// SPDX-License-Identifier: GPL-3.0

pragma solidity 0.8.30;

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
    function transferFrom(address from, address to, uint amount) external returns (bool);
    function transfer(address to, uint amount) external returns (bool);
    function balanceOf(address account) external view returns (uint);
    function decimals() external view returns (uint8);
    function transferOwnership(address newOwner) external returns (bool); 

}

interface IBVault {
    function depositFor(uint256 amount, address _user, uint _type) external;
    function getFeeConfiguration() external view returns (uint256, uint256);
    function backendSigner() external view returns (address);
    function depositFromCommission(uint256 amount , address _user, uint _choiceOf60, uint _choiceOf40) external;
    function depositFromClaim(uint256 amount , address _user, uint _choice) external;
}

interface IMasterTreasury {
    function parentOf(address _user) external view returns (address);
    function MASTER_REFERRER() external view returns (address);
    function getUserChildCount(address _user) external view returns (uint256);
    function getUserExistence(address _user) external view returns (bool);
    function getUserEligibleToExchange(
        address _user
    ) external view returns (bool);
}

contract Masterchef is Initializable, OwnableUpgradeable {
   using SafeMath for uint256;
    // Info of each user.
    struct UserInfo {
        uint256 amount;         // How many LP tokens the user has provided.
        uint256 rewardDebt;     // Reward debt. See explanation below.
        uint256 lastRewardBlock; // lastClaimbed Reward
        uint256 lastWithdrawal;
    }

    // Info of each pool.
    struct PoolInfo {
        IBEP20 lpToken;           // Address of LP token contract.
        uint256 allocPoint;       // How many allocation points assigned to this pool. BYDs to distribute per block.
        uint256 lastRewardBlock;  // Last block number that BYDs distribution occurs.
        uint16 depositFeeBP;      // Deposit fee in basis points
        bool emergencyWithdrawnable; // enable by the owner
        bool onlyOwneraccess;
        uint256 minRewardPerBlock;
        uint256 maxRewardPerBlock;
    }

    struct Eligiblity{
        uint256 directSponser;
        uint256 bydStaked;
    }

    // The BYD TOKEN!
    IBEP20 public BYD;
    IBVault public BVault;
    // Dev address.
    address public devaddr;
    // BYD tokens created per block.
    uint256 public BYDPerBlock;
    // Bonus muliplier for early BYD makers.
    uint256 public constant BONUS_MULTIPLIER = 1;
    // Deposit Fee address
    address public feeAddress;

    // Info of each pool.
    PoolInfo[] public poolInfo;
    Eligiblity[] public eligiblity;
    uint256[] public MATCHING_BONUS;
    // Info of each user that stakes LP tokens.
    mapping (uint256 => mapping (address => UserInfo)) public userInfo;
    // Total allocation points. Must be the sum of all allocation points in all pools.
    uint256 public totalAllocPoint;
    // The block number when BYD mining starts.
    uint256 public startBlock;
    uint public nonce;
    
    uint256 public intervalBlock;
    uint256 public TEN_LEVEL_BOUNS; // 4 %
    uint256 public FIFTEEN_LEVEL_BOUNS; // 2 %
    uint256 public RANKING_POOL; // 20 %
    uint256 public DIVISOR;
    address public MASTER_TREASURY;
    uint256 public BYD_POOL_ID;

    mapping (address => uint256) public lastClaimedDailyReward;
    mapping (address => uint256) public lastClaimedPendingReward;

    uint256 constant ONE_DAY = 86400;       // seconds in a day
    uint256 constant IST_OFFSET = 5 * 3600 + 30 * 60; // 5h30m in seconds = 19800

    event Deposit(address indexed user, uint256 indexed pid, uint256 amount);
    event Withdraw(address indexed user, uint256 indexed pid, uint256 amount);
    event EmergencyWithdraw(address indexed user, uint256 indexed pid, uint256 amount);
    event Commission(address indexed _from, address indexed _to, address _token, uint256 _commission, string _type);
    event StakingReward(address indexed _user, uint256 _timestamp, uint256 _commission);
    event DistributeCommission(address indexed _user, uint256 _timestamp, uint256 _commission);

    function initialize() public initializer {
        __Ownable_init(msg.sender);
        // BYDPerBlock = _BYDPerBlock;
        // startBlock = _startBlock;
        totalAllocPoint = 0;
        nonce = 0;
        intervalBlock = 86400;
        TEN_LEVEL_BOUNS = 400;
        FIFTEEN_LEVEL_BOUNS = 200;
        RANKING_POOL = 2000;
        DIVISOR = 10 ** 4;
        devaddr = msg.sender;
        feeAddress = msg.sender;
    }

    function poolLength() external view returns (uint256) {
        return poolInfo.length;
    }

    function pooldata() external  view returns  (PoolInfo[] memory){
        return poolInfo;
    }

    function setEligiblity(uint256 _eid, uint256 _directs, uint256 _staked) external onlyOwner {
        eligiblity[_eid].directSponser = _directs;
        eligiblity[_eid].bydStaked = _staked;
    }

    function setMatchingBonus(uint _level,uint256 _percent) external onlyOwner {
        MATCHING_BONUS[_level] = _percent;
    }

    function setBulkEligiblity(uint256[] memory _directs, uint256[] memory _staked) external onlyOwner {
        for(uint i=0;i<_directs.length ; i++ ) {
            eligiblity[i].directSponser = _directs[i];
            eligiblity[i].bydStaked = _staked[i]; 
        }
    }

    function addBulkEligiblity(uint256[] memory _directs, uint256[] memory _staked) external onlyOwner {
        for(uint i=0;i<_directs.length ; i++ ) {
            eligiblity.push(Eligiblity({
                directSponser: _directs[i],
                bydStaked:  _staked[i]
            }));
        }
    }

    function editPercentages(uint256 _levelBonus, uint256 _topBonus, uint256 _rankPool) external onlyOwner {
        TEN_LEVEL_BOUNS = _levelBonus; 
        FIFTEEN_LEVEL_BOUNS = _topBonus;
        RANKING_POOL = _rankPool; 
    }

    function setEnvironment(address _master_treasury, IBVault _bydVault, IBEP20 _byd, uint256 _byd_id ) external onlyOwner {
        MASTER_TREASURY = _master_treasury;
        BVault = _bydVault;
        BYD_POOL_ID = _byd_id;
        BYD = _byd;
    }

    function setDivisor(uint256 _divisor) external onlyOwner {
        require(_divisor > 10**2, "Divisor should be about 100 !");
        DIVISOR = _divisor;
    }

    function add(uint256 _allocPoint, IBEP20 _lpToken, uint16 _depositFeeBP,bool _onlyOwners, uint256 _min, uint256 _max) public onlyOwner {
        require(_depositFeeBP <= 10000, "add: invalid deposit fee basis points");
        uint256 lastRewardBlock = block.number > startBlock ? block.number : startBlock;
        totalAllocPoint = totalAllocPoint.add(_allocPoint);
        poolInfo.push(PoolInfo({
            lpToken: _lpToken,
            allocPoint: _allocPoint,
            lastRewardBlock: lastRewardBlock,
            emergencyWithdrawnable: false,
            depositFeeBP: _depositFeeBP,
            onlyOwneraccess: _onlyOwners,
            minRewardPerBlock: _min,
            maxRewardPerBlock: _max
        }));
    }

    function set(uint256 _pid, uint256 _allocPoint, uint16 _depositFeeBP,bool _onlyOwners,uint256 _min, uint256 _max) public onlyOwner {
        require(_depositFeeBP <= 10000, "set: invalid deposit fee basis points");
        totalAllocPoint = totalAllocPoint.sub(poolInfo[_pid].allocPoint).add(_allocPoint);
        poolInfo[_pid].allocPoint = _allocPoint;
        poolInfo[_pid].depositFeeBP = _depositFeeBP;
        poolInfo[_pid].onlyOwneraccess = _onlyOwners;
        poolInfo[_pid].minRewardPerBlock = _min;
        poolInfo[_pid].maxRewardPerBlock = _max;
    }

    // Return reward multiplier over the given _from to _to block.
    function getMultiplier(uint256 _from, uint256 _to) public pure returns (uint256) {
        return _to.sub(_from).mul(BONUS_MULTIPLIER);
    }


    function claim(uint256 _pid, uint256 _amount, bytes memory signature) public  {
        UserInfo storage user = userInfo[_pid][msg.sender];
        require(verify(msg.sender, _amount, user.lastRewardBlock, signature), "Invalid signature");
        uint256 BYDReward = _amount;
        if(BYDReward > 0) {
        // transfer MLM rewards
        safeBYDTransfer(msg.sender, BYDReward,_pid);
        user.lastRewardBlock= block.number;
        }
    }

    // Deposit USDT for BYD allocation.
    function deposit(uint256 _pid, uint256 _amount) public {
        require(
            IMasterTreasury(MASTER_TREASURY).getUserEligibleToExchange(
                msg.sender
            ),
            "Exchange: User is not eligible to exchange BYD"
        );
        PoolInfo storage pool = poolInfo[_pid];
        UserInfo storage user = userInfo[_pid][msg.sender];
        if(pool.onlyOwneraccess){
             require(owner() == _msgSender(), "Ownable: caller is not the owner");
        }
        if(_amount > 0) {
            pool.lpToken.transferFrom(address(msg.sender), address(this), _amount);
            if(user.lastRewardBlock == 0)
            user.lastRewardBlock=block.number;
            
            if(pool.depositFeeBP > 0){
                uint256 depositFee = _amount.mul(pool.depositFeeBP).div(DIVISOR);
                pool.lpToken.transfer(feeAddress, depositFee);
                user.amount = user.amount.add(_amount).sub(depositFee);
            }else{
                user.amount = user.amount.add(_amount);
            }
        }
        user.rewardDebt = (user.rewardDebt);
        emit Deposit(msg.sender, _pid, _amount);
    }

    // Deposit USDT for BYD allocation.
    function depositForUser(uint256 _pid, address _user, uint256 _amount) public {
        PoolInfo storage pool = poolInfo[_pid];
        UserInfo storage user = userInfo[_pid][_user];
        if(pool.onlyOwneraccess){
             require(owner() == _msgSender(), "Ownable: caller is not the owner");
        }
        if(_amount > 0) {
            pool.lpToken.transferFrom(address(msg.sender), address(this), _amount);
            if(user.lastRewardBlock == 0)
            user.lastRewardBlock=block.number;
            
            if(pool.depositFeeBP > 0){
                uint256 depositFee = _amount.mul(pool.depositFeeBP).div(DIVISOR);
                pool.lpToken.transfer(feeAddress, depositFee);
                user.amount = user.amount.add(_amount).sub(depositFee);
            }else{
                user.amount = user.amount.add(_amount);
            }
        }
        user.rewardDebt = user.rewardDebt;
        emit Deposit(_user, _pid, _amount);
    }

    /* 

    // WE NO LONGER USE WITHDRAW

    function withdrawlChecker(uint256 _pid, address _user, uint256 amount) internal view returns (bool) {
        UserInfo storage user = userInfo[_pid][_user];
        (uint256 minWithdrawl, uint256 intervalPeriod) = BVault.getFeeConfiguration();
        uint256 _eligibleClaimableAmount = user.amount.mul(minWithdrawl).div(DIVISOR);
        require(user.lastWithdrawal.add(intervalPeriod)<= block.timestamp,"Withdrawl Checker: Invalid Withdrawal Limit");
        require(_eligibleClaimableAmount>=amount,"Withdrawl Checker:  Invalid Withdraw amount");
        return true;
    }       

    // Withdraw LP tokens from MasterChef.
    function withdraw(uint256 _pid, uint256 _amount,bytes memory signature) public {
        PoolInfo storage pool = poolInfo[_pid];
        UserInfo storage user = userInfo[_pid][msg.sender];
        require(verify(msg.sender, _amount, user.lastRewardBlock, signature), "Invalid signature");
         if(pool.onlyOwneraccess){
             require(owner() == _msgSender(), "Ownable: caller is not the owner");
        }
        require(user.amount >= _amount, "withdraw: not good");
       if(_amount > 0) {
            withdrawlChecker(_pid,msg.sender,_amount);
            user.amount = user.amount >= (_amount) ? user.amount.sub(_amount) : 0;
            pool.lpToken.transfer(address(msg.sender), _amount);
            user.lastWithdrawal = block.timestamp;
            user.lastRewardBlock = block.number;
        }
       user.rewardDebt = (user.rewardDebt);
        emit Withdraw(msg.sender, _pid, _amount);
    }
    */
    
    function setIntervalBlock(uint256 _interval) external onlyOwner{
        intervalBlock = _interval;
    }

    function setEmergencyWithdrawnable(uint256 _pid, bool _allowed)
        public
        onlyOwner
    {
        poolInfo[_pid].emergencyWithdrawnable = _allowed;
    }

    // Withdraw without caring about rewards. EMERGENCY ONLY.
    function emergencyWithdraw(uint256 _pid) public {
        PoolInfo storage pool = poolInfo[_pid];
        require(
            pool.emergencyWithdrawnable,
            "!emergencyWithdrawnable not allowed"
        );
        UserInfo storage user = userInfo[_pid][msg.sender];
        uint256 amount = user.amount;
        user.amount = 0;
        user.rewardDebt = 0;
        pool.lpToken.transfer(address(msg.sender), amount);
        emit EmergencyWithdraw(msg.sender, _pid, amount);
    }
    
    function getEqualientToken(uint256 _tokenIn,uint256 _tokenOut,uint256 _amount) public pure returns (uint256){
         return _tokenIn > _tokenOut ? _amount.mul(uint256(1)).div((10**(_tokenIn).sub(_tokenOut))) : _amount.mul(uint256(1)).mul((10**(_tokenOut).sub(_tokenIn)));
    }

    // Only used when rewards comes into the place
    function safeBYDTransfer(address _to, uint256 _amount,uint256 _pid) internal {
        PoolInfo memory pool = poolInfo[_pid];
        // commission takes place
        if(BYD.decimals() != pool.lpToken.decimals()){
         _amount = getEqualientToken(pool.lpToken.decimals(),BYD.decimals(),_amount);
        }
        // _amount should be depositedOn BYDVAULT
        BVault.depositFor(_amount,_to,1);
    }

    // Update dev address by the previous dev.
    function dev(address _devaddr) public {
        require(msg.sender == devaddr, "dev: wut?");
        devaddr = _devaddr;
    }

    //EMERGENCYSafe
    function withdrawSafe(address _addr,uint256 amount) public{
       require(msg.sender == devaddr, "dev: wut?");
       BYD.transfer(_addr, amount);
    }

    function changeTokenOwner(address _addr) public onlyOwner{
       BYD.transferOwnership(_addr);
    }

    function setFeeAddress(address _feeAddress) public{
        require(msg.sender == feeAddress, "setFeeAddress: FORBIDDEN");
        feeAddress = _feeAddress;
    }

    function updateEmissionRate(uint256 _BYDPerBlock) public onlyOwner {
        BYDPerBlock = _BYDPerBlock;
    }

    function setFeeEnv(address _dev, address _fee) external onlyOwner {
        devaddr = _dev;
        feeAddress = _fee;
    }

    function addMatchingBonus(uint256[] memory _percent) external onlyOwner {
        for(uint i=0;i<_percent.length ; i++ ) {
            MATCHING_BONUS.push(_percent[i]);
        }
    }

    function getMessageHash(
        address _to,
        uint256 _amount,
        uint256 _lastRewardBlock
    ) public pure returns (bytes32) {
        return keccak256(abi.encodePacked(_to, _amount,_lastRewardBlock));
    }   

    function verify(
        address _to,
        uint256 _amount,
        uint256 _lastRewardBlock,
        bytes memory signature
    ) public view returns (bool) {
        bytes32 messageHash = getMessageHash(_to, _amount,_lastRewardBlock);
        bytes32 ethSignedMessageHash = getEthSignedMessageHash(messageHash);

        return recoverSigner(ethSignedMessageHash, signature) ==  BVault.backendSigner();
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

    function getEligiblity() public view returns (Eligiblity[] memory){
        return eligiblity;
    }

    function getRewardDayStart(uint256 claimTimestamp) public pure returns (uint256) {
        // Shift into "IST view"
        if(claimTimestamp == 0){
            return 0;
        }
        uint256 claimIST = claimTimestamp + IST_OFFSET;

        // Compute the IST day number
        uint256 dayNumber = claimIST / ONE_DAY;

        // 10:30 AM IST in seconds since epoch = dayNumber * ONE_DAY + 10:30*3600 seconds
        uint256 rewardStartIST = dayNumber * ONE_DAY + 10 * 3600 + 30 * 60;

        // Convert back to UTC timestamp
        uint256 rewardStartUTC;
        if (claimTimestamp < (rewardStartIST - IST_OFFSET)) {
            // If claim is before the day's 10:30 IST, use previous day
            rewardStartUTC = rewardStartIST - ONE_DAY - IST_OFFSET;
        } else {
            rewardStartUTC = rewardStartIST - IST_OFFSET;
        }

        return rewardStartUTC;
    }



    function claimPendingCommission(uint256 _amount, uint _choiceOf60, uint _choiceOf40, bytes memory signature) public {
        require(verify(msg.sender, _amount, nonce, signature), "Invalid signature");
        require(block.timestamp > lastClaimedPendingReward[msg.sender] + 86400, "Unauthorised Request: You can claim only once within 24 HRS !");
        nonce++;
        BVault.depositFromCommission(_amount, msg.sender, _choiceOf60, _choiceOf40);
        lastClaimedPendingReward[msg.sender] = (block.timestamp);
        emit DistributeCommission(msg.sender, block.timestamp, _amount);
    }

    function claimDailyReward(uint256 _pid, uint256 _amount, uint _choice, bytes memory signature)public {
        UserInfo storage user = userInfo[_pid][msg.sender];
        require(verify(msg.sender, _amount, user.lastRewardBlock, signature), "Invalid signature");
        require(block.timestamp > getRewardDayStart(lastClaimedDailyReward[msg.sender]) + 86400, "Unauthorised Request: You can claim only once within 24 HRS !");
        require(_amount > 0, "Invalid amount");
        BVault.depositFromClaim(_amount, msg.sender, _choice);
        user.lastRewardBlock= block.number;
        lastClaimedDailyReward[msg.sender] = (block.timestamp);
        emit StakingReward(msg.sender, block.timestamp, _amount);
    }
    
}