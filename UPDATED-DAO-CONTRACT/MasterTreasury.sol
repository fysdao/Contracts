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
    function sub(
        uint256 a,
        uint256 b,
        string memory errorMessage
    ) internal pure returns (uint256) {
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
    function div(
        uint256 a,
        uint256 b,
        string memory errorMessage
    ) internal pure returns (uint256) {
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
    function mod(
        uint256 a,
        uint256 b,
        string memory errorMessage
    ) internal pure returns (uint256) {
        require(b != 0, errorMessage);
        return a % b;
    }
}

interface IERC20 {
    function transferFrom(address from, address to, uint amount) external;
    function transfer(address to, uint amount) external;
    function balanceOf(address account) external view returns (uint);
    function decimals() external view returns (uint8);
}
interface IBVault {
    function depositFor(uint256 amount , address _user, uint _type) external;
    function getFeeConfiguration() external view returns (uint256,uint256);
    function exchangeByd(bool _isIn,uint256 amount) external;
    function BYD() external returns (address);
    function backendSigner() external view returns (address);
}

interface IExchange {
    struct Tier {
        string nftName;
        uint256 nftPower;
        uint256 nftId;
        uint256 nftPrice;
        uint256 nftQuantity;
        string nftUri;
    }
    function getAmountsOut(bool _isBuy,uint256 _amountIn) external view returns (uint256);
    function getNFTPower(address _user) external view returns (uint256);
    function getTier(uint256 _tierId) external view returns (IExchange.Tier memory);
}



contract MasterTreasury is Initializable, OwnableUpgradeable {
    using SafeMath for uint256;

    struct UserInfo {
        string name;
        uint256 childernCount;
        uint256 usdtEarned;
        uint256 weight;
        uint subID;
        bool isSubActive;
        bool isDetained;
        bool isExists;
    }

    struct Subscription {
        uint256 planAmount;
        uint256 validity;
        string name;
        uint subID;
        uint256 createdOn;
        uint256 updatedOn;
        uint subPercent;
    }

    struct UserSubscription {
        uint256 planAmount;
        uint256 expiresOn;
        uint256 activatedOn;
        uint256 boughtOn;
        uint subID;
    }

    mapping(address => UserInfo) private _userInfos;
    mapping(address => address[]) public _children; //for children dev_murugavel
    mapping(address => bool) public whitelistedContracts;
    Subscription[] public subscriptions;
    mapping(address => UserSubscription[]) private _userSubs;
    mapping(address => address) public parentOf;
    mapping(string => address) public userNames;
    address public MASTER_REFERRER;
    address public USDT;
    address public STAKER;
    address public BYD_VAULT;
    uint256[] public MATCHING_BONUS;
    uint256 public TEN_LEVEL_BOUNS; // 4 %
    uint256 public FIFTEEN_LEVEL_BOUNS; // 2 %
    uint256 public DIVISOR;
    uint256 public REFERAL_BONUS; // 60 %
    uint256 public LIQUIDITY_FEE; // 20 %
    uint256 public TREASURY_FEE; // 20 %
    uint256 public SUBSCRIPTIONCOUNT;
    uint256 private TREASURY_USDT_VAULT_BALANCE;
    uint256 public USDT_REWARD_PERCENT;
    uint256 public BYD_REWARD_PERCENT;
    address public EXCHANGE;
    mapping ( address => uint256 ) public lastClaimedPSPReward;

    event Allocation(
        address indexed _from,
        uint256 _amount,
        address _token,
        string _type
    );
    event Commission(
        address indexed _from,
        address indexed _to,
        address _token,
        uint256 _commission,
        string _type
    );
    event Register(address indexed _user, string _name, address _referrer);
    event Upgrade(address indexed _user, uint _subID);
    event Swap(
        address indexed _user,
        address indexed from,
        address indexed to,
        uint256 _amount,
        string _type
    );
    event UpgradeError(address indexed _user, string reason);
    event ProfitSharingPoolReward(address indexed _from, uint256 _amount, address _token, string _type);

    function initialize() public initializer {
        __Ownable_init(msg.sender);
        TEN_LEVEL_BOUNS = 400;
        FIFTEEN_LEVEL_BOUNS = 200;
        DIVISOR = 10 ** 4;
        REFERAL_BONUS = 6000;
        LIQUIDITY_FEE = 2000;
        TREASURY_FEE = 2000;
        SUBSCRIPTIONCOUNT = 0;
        USDT_REWARD_PERCENT = 60 * 100;
        BYD_REWARD_PERCENT = 40 * 100;
    }
    modifier onlyWhitelisted() {
        require(whitelistedContracts[msg.sender], "Caller is not Whitelisted");
        _;
    }

    function setRewardPercent(uint256 _usdt, uint256 _byd) external onlyOwner {
        require(
            _usdt.add(_byd) == DIVISOR,
            "Sum of USDT and BYD should be 100%"
        );
        USDT_REWARD_PERCENT = _usdt;
        BYD_REWARD_PERCENT = _byd;
    }

    function setEnvironment(
        address _staker,
        address _bydVault,
        address _exchange
    ) external onlyOwner {
        STAKER = _staker;
        BYD_VAULT = _bydVault;
        EXCHANGE = _exchange;
    }

    function editWhitelist(address _contract, bool _value) external onlyOwner {
        whitelistedContracts[_contract] = _value;
    }

    function upgradeSubscription(uint _subID, uint256 _activeOn) public {
        UserInfo storage _user = _userInfos[msg.sender];
        require(_user.isExists, "EXISTS: User does not exists !");
        require(_subID < subscriptions.length, "Invalid subscription ID");
        require(_userSubs[msg.sender].length > 0, "No previous subscription to upgrade");
        UserSubscription memory _userSub = _userSubs[msg.sender][
            _userSubs[msg.sender].length - 1
        ];
        if(_activeOn > block.timestamp){
            require(_userSub.expiresOn == _activeOn, "Invalid Activation date !");
        }
        Subscription memory sub = subscriptions[_subID];
        IERC20(USDT).transferFrom(msg.sender, address(this), sub.planAmount); // transfer usdt
        // condtion, prev plan
        UserSubscription memory userSub = UserSubscription({
            planAmount: sub.planAmount,
            expiresOn: _activeOn.add(sub.validity),
            activatedOn: _activeOn,
            boughtOn: block.timestamp,
            subID: _subID
        });
        _userSubs[msg.sender].push(userSub);
        distribute(msg.sender, sub.planAmount);
        emit Upgrade(msg.sender, _subID);
    }

    function withdrawTreasury(uint256 _amount) external onlyOwner {
        require(
            _amount <= TREASURY_USDT_VAULT_BALANCE,
            "EXCEEDS: Request invalid Amount!"
        );
        TREASURY_USDT_VAULT_BALANCE = TREASURY_USDT_VAULT_BALANCE.sub(_amount);
        IERC20(USDT).transfer(msg.sender, _amount);
    }

    function exchangeUSDT(
        bool _isIn,
        uint256 _amount
    ) external onlyWhitelisted returns (bool success) {
        if (_isIn) {
            // usdt coming in
            IERC20(USDT).transferFrom(msg.sender, address(this), _amount);
            transferToTreasury(msg.sender, _amount, USDT, "USDT-SWAP-IN");
        } else {
            // usdt going out
            IERC20(USDT).transfer(msg.sender, _amount);
            transferfromTreasury(msg.sender, _amount, USDT, "USDT-SWAP-OUT");
        }
        return true;
    }

    function distributeNFTrewards(
        address _user,
        uint256 _amount
    ) external onlyWhitelisted {
        distribute(_user, _amount);
    }

    function distributeProductrewards(
        address _user,
        address _referrer,
        uint256 _amount
    ) external onlyWhitelisted {

        address originalParent = parentOf[_user];
        parentOf[_user] = _referrer;
        distribute(_user, _amount);
        parentOf[_user] = originalParent;
    }

    function getTreasuryBalance() public view returns (uint256) {
        return TREASURY_USDT_VAULT_BALANCE;
    }

    function transferToTreasury(
        address _from,
        uint256 _amount,
        address _token,
        string memory _type
    ) internal {
        TREASURY_USDT_VAULT_BALANCE = TREASURY_USDT_VAULT_BALANCE.add(_amount);
        emit Allocation(_from, _amount, _token, _type);
    }

    function transferfromTreasury(
        address _from,
        uint256 _amount,
        address _token,
        string memory _type
    ) internal {
        TREASURY_USDT_VAULT_BALANCE = TREASURY_USDT_VAULT_BALANCE.sub(_amount);
        emit Allocation(_from, _amount, _token, _type);
    }

   function distribute(address _user, uint256 _amount) internal {

        uint256 refBonus = _amount;

        uint256 liqBonus = _amount.mul(LIQUIDITY_FEE).div(DIVISOR);

        uint256 treBonus = _amount.mul(TREASURY_FEE).div(DIVISOR);

        uint256 refUtilised = distributeMultilevelRewards(_user, refBonus);

        refUtilised = refUtilised.add(liqBonus.add(treBonus));

        transferToTreasury(_user, treBonus, USDT, "MASTER-TREASURY");

        transferToTreasury(_user, liqBonus, USDT, "LIQUIDITY-FEE");

        if (refBonus.sub(refUtilised) > 0) {

            transferToTreasury(

                _user,

                refBonus.sub(refUtilised),

                USDT,

                "REFERRAL-LEFT-OVER"

            );

        }

    }

    function setMatchingBonus(
        uint _level,
        uint256 _percent
    ) external onlyOwner {
        MATCHING_BONUS[_level] = _percent;
    }

    

    function setLevelBonus(
        uint256 _tenLevel,
        uint256 _fifteenLevel
    ) external onlyOwner {
        TEN_LEVEL_BOUNS = _tenLevel;
        FIFTEEN_LEVEL_BOUNS = _fifteenLevel;
    }

    function findEligibleParent(address _user) internal view returns (address) {
        address eligibleUser = _user;
        while (true) {
            if (eligibleUser == address(0)) {
                eligibleUser = MASTER_REFERRER;
                break;
            }
            if (isQualifiedForMatchingBonus(eligibleUser)) {
                break;
            } else {
                eligibleUser = parentOf[eligibleUser];
            }
        }
        return eligibleUser;
    }

    function findEligibleLevelParent(
        address _user,
        uint256 _level
    ) internal view returns (address) {
        address eligibleUser = _user;
        while (true) {
            if (eligibleUser == address(0)) {
                eligibleUser = MASTER_REFERRER;
                break;
            }
            if (isQualifiedForLevelBonus(eligibleUser, _level)) {
                break;
            } else {
                eligibleUser = parentOf[eligibleUser];
            }
        }
        return eligibleUser;
    }

    function isQualifiedForMatchingBonus(
        address _user
    ) public view returns (bool) {
        if (_user == MASTER_REFERRER) return true; // MASTER is always eligible
        UserInfo storage user = _userInfos[_user];
        uint256 minTierPoints = IExchange(EXCHANGE).getTier(3).nftPower;
        bool isEligible = user.childernCount >= 5  && IExchange(EXCHANGE).getNFTPower(_user) >= minTierPoints; // && need to add NFT tier verification
        return isEligible;
    }

    function isQualifiedForLevelBonus(
        address _user,
        uint256 _level
    ) public view returns (bool) {
        if (_user == MASTER_REFERRER) return true; // MASTER is always eligible
        UserInfo storage user = _userInfos[_user];
        bool isEligible = user.childernCount >= _level + 1; // && need to add NFT tier verification
        return isEligible;
    }

    function getUserChildren(
        address user
    ) public view returns (address[] memory) {
        return _children[user];
    }

    function distributeMatchingBonus(
        address _user,
        uint256 _amount
    ) internal returns (uint256) {
        address rootUser = _user;
        uint256 balance = _amount;
        for (uint i = 0; i < MATCHING_BONUS.length; i++) {
            if (balance == 0) break;
            if(MATCHING_BONUS[i]<=0) continue;
            address levelUser = parentOf[_user];
            if (!isQualifiedForMatchingBonus(levelUser)) {
                levelUser = findEligibleParent(levelUser);
            }
            if (!_userInfos[levelUser].isExists) levelUser = MASTER_REFERRER;
            uint256 reward = _amount.mul(MATCHING_BONUS[i]).div(DIVISOR);
            transferReward(USDT, rootUser, levelUser, reward, "MATCHING-BONUS");
            balance = balance.sub(reward);
            _user = levelUser;
        }
        return _amount.sub(balance);
    }

    function transferReward(
        address _token,
        address _from,
        address _to,
        uint256 _amount,
        string memory _type
    ) internal {
        // transfer reward has 60% to wallet, 40% convert to BYD tokens
        uint256 _amountInUsdt = _amount.mul(USDT_REWARD_PERCENT).div(DIVISOR);
        uint256 _amountInByd = _amount.mul(BYD_REWARD_PERCENT).div(DIVISOR);
        // transfer BYD tokens to BYD vault
        _amountInByd = IExchange(EXCHANGE).getAmountsOut(true, _amountInByd);
        // if(_amountInByd <= 0){return;}
        IBVault(BYD_VAULT).depositFor(_amountInByd, _to, 2);
        emit Swap(
            _to,
            _token,
            IBVault(BYD_VAULT).BYD(),
            _amountInByd,
            "INTERNAL-EXCHANGE"
        );
        emit Commission(_from, _to, IBVault(BYD_VAULT).BYD(), _amountInByd, _type);
        // transfer USDT tokens to wallet
        // if(_amountInUsdt <= 0){return;}
        IERC20(_token).transfer(_to, _amountInUsdt);
        _userInfos[_to].usdtEarned = _userInfos[_to].usdtEarned.add(
            _amountInUsdt
        );
        emit Commission(_from, _to, _token, _amountInUsdt, _type);
    }

    function distributeMultilevelRewards(
        address _user,
        uint256 _amount
    ) internal returns (uint256) {
        address rootUser = _user;
        uint256 balance = _amount;
        uint256 fourPercent = _amount.mul(TEN_LEVEL_BOUNS).div(DIVISOR);
        uint256 twoPercent = _amount.mul(FIFTEEN_LEVEL_BOUNS).div(DIVISOR);
        for (uint i = 0; i < 15; i++) {
            if (balance == 0) break;
            address levelUser = parentOf[_user];
            address userOfLevel = levelUser;
            if (!isQualifiedForLevelBonus(levelUser, i)) {
                levelUser = findEligibleLevelParent(levelUser, i);
            }
            if (!_userInfos[levelUser].isExists) levelUser = MASTER_REFERRER;
            uint256 reward = i > 9 ? twoPercent : fourPercent;
            transferReward(USDT, rootUser, levelUser, reward, "MULTI-LEVEL");
            balance = balance.sub(reward);
            // when user recieves the level reward, the matching income should be distributed to their parents L1,L2,L3
            uint256 utilised = distributeMatchingBonus(levelUser, reward);
            balance = balance.sub(utilised);
            _user = userOfLevel;
        }
        return _amount.sub(balance);
    }

    function register(
        address _referrer,
        string memory _name,
        uint _subID
    ) public {
        // Only for new users
        if (_referrer == address(0) || !_userInfos[_referrer].isExists)
            _referrer = MASTER_REFERRER;
        UserInfo storage _newUser = _userInfos[msg.sender];
        require(
            userNames[_name] == address(0),
            "EXISTS: Username already exists !"
        );
        _newUser.name = _name;
        _newUser.isExists = true;
        userNames[_name] = msg.sender;
        parentOf[msg.sender] = _referrer;
        _userInfos[_referrer].childernCount =
            _userInfos[_referrer].childernCount +
            1;
        Subscription memory sub = subscriptions[_subID];
        IERC20(USDT).transferFrom(msg.sender, address(this), sub.planAmount); // transfer usdt
        UserSubscription memory userSub = UserSubscription({
            planAmount: sub.planAmount,
            expiresOn: block.timestamp.add(sub.validity),
            activatedOn: block.timestamp,
            boughtOn: block.timestamp,
            subID: _subID
        });
        _userSubs[msg.sender].push(userSub);
        _children[_referrer].push(msg.sender); //for referal array dev_murugavel
        distribute(msg.sender, sub.planAmount);
        emit Register(msg.sender, _name, _referrer);
    }

    function setMaster(address _master) external onlyOwner {
        MASTER_REFERRER = _master;
    }

    function setUSDT(address _usdt) external onlyOwner {
        USDT = _usdt;
    }

    function add(
        uint256 _planAmount,
        uint256 _validity,
        string calldata _name,
        uint256 _subPercent
    ) public onlyOwner {
        Subscription memory subs = Subscription({
            planAmount: _planAmount,
            validity: _validity,
            name: _name,
            subID: subscriptions.length,
            createdOn: block.timestamp,
            updatedOn: block.timestamp,
            subPercent: _subPercent
        });
        subscriptions.push(subs);
    }

    function getAllSubscription() public view returns (Subscription[] memory) {
        return subscriptions;
    }

    function set(
        uint _subID,
        uint256 _planAmount,
        uint256 _validity,
        string calldata _name,
        uint256 _subPercent
    ) public onlyOwner {
        Subscription storage subs = subscriptions[_subID];
        subs.name = _name;
        subs.planAmount = _planAmount;
        subs.validity = _validity;
        subs.updatedOn = block.timestamp;
        subs.subPercent = _subPercent;
    }

    function getActiveSubscription(
        address _user
    ) internal view returns (uint, bool) {
        UserSubscription memory _userSub = _userSubs[_user][
            _userSubs[_user].length - 1
        ]; // REMEMEBER ACTIVE PLAN ALWAYS GOES LAST
        return (_userSub.subID, _userSub.expiresOn >= block.timestamp);
    }

    function getSubscriptions(
        address _user
    ) public view returns (UserSubscription[] memory) {
        UserSubscription[] memory _subs = _userSubs[_user];
        return _subs;
    }

    function getUserInfo(address _user) public view returns (UserInfo memory) {
        UserInfo memory _userOne = _userInfos[_user];
        (uint _subID, bool _isActive) = getActiveSubscription(_user);
        _userOne.isSubActive = _isActive;
        _userOne.subID = _subID;
        return _userOne;
    }

    function getUserChildCount(address _user) public view returns (uint256) {
        UserInfo memory _userOne = _userInfos[_user];
        return _userOne.childernCount;
    }

    function getUserEligibleToExchange(
        address _user
    ) external view returns (bool) {
        (, bool _isActive) = getActiveSubscription(_user);
        return _isActive;
    }

    function adminWithdrawl(
        address _token,
        uint256 _amount
    ) external onlyOwner {
        IERC20(_token).transfer(msg.sender, _amount);
    }

    function getUserExistence(address _user) public view returns (bool){
        return _userInfos[_user].isExists;
    }

    function addMatchingBonus(uint256[] memory _percent) external onlyOwner {
        for(uint i=0;i<_percent.length ; i++ ) {
            MATCHING_BONUS.push(_percent[i]);
        }
    }

    function fillTreasury(uint256 _amount) external onlyOwner {
        transferToTreasury(msg.sender, _amount, USDT, "MASTER-TREASURY-REFILL");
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

        return recoverSigner(ethSignedMessageHash, signature) ==  IBVault(BYD_VAULT).backendSigner();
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

    function claimPSPReward(uint256 _amount, bytes memory signature, string memory _type)public {
        require(verify(msg.sender, _amount, lastClaimedPSPReward[msg.sender], signature), "Invalid signature");
        require(block.timestamp > lastClaimedPSPReward[msg.sender] + 604800, "Unauthorised Request: You can claim only once a week !");
        require(_amount > 0, "Invalid amount");
        require(TREASURY_USDT_VAULT_BALANCE >= _amount,"No funds left in treasury !");
        TREASURY_USDT_VAULT_BALANCE = TREASURY_USDT_VAULT_BALANCE.sub(_amount);
        IERC20(USDT).transfer(msg.sender,_amount);
        lastClaimedPSPReward[msg.sender] = (block.timestamp);
        emit ProfitSharingPoolReward(msg.sender, _amount,USDT,_type);
    }
}
