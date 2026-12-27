// Only invited adult testers. Slot one belongs to the lobby owner. Guests
// sort by canonical EOS identifier, never by notification arrival order.
using Clock=std::chrono::steady_clock;
Clock::time_point deadline{}, nextOffer{};
EOS_ProductUserId target=nullptr;
GuestList<EOS_ProductUserId> guests;
uintptr_t inviteAttempt=0;
bool joining=false;
uint32_t world=0;
bool dirtyRoster=false;
std::vector<EOS_ProductUserId> aliases;
bool expired() { return Clock::now()>=deadline; }
void resetPair() {
    detachAudio(); peers.fill(nullptr);
    guests={}; dirtyRoster=false; aliases.clear();
    joining=false; target=nullptr; world=0; deadline={};
}
void EOS_CALL invited(const EOS_Lobby_SendInviteCallbackInfo* r) {
    auto attempt=reinterpret_cast<uintptr_t>(r->ClientData);
    if (r->ResultCode!=EOS_EResult::EOS_Success && guests.cancel(attempt)) {
        emit("offers:"+std::to_string(guests.size()));
        emit("invite_error");
    }
}
int seated() {
    int n=0;
    for (auto id:peers) if (id) ++n;
    return n;
}
bool offer(const std::string& id) {
    if (lobbyId.empty() || peers[1]!=me || joining || id.size()!=32 ||
        id.find_first_not_of("0123456789abcdefABCDEF")!=std::string::npos) return false;
    auto player=EOS_ProductUserId_FromString(id.c_str());
    if (!player || slot(player) || !EOS_ProductUserId_IsValid(player)) return false;
    if (seated()>=stationSeats) { emit("full"); return true; }
    if (!guests.add(player,seated(),Clock::now(),++inviteAttempt)) return false;
    EOS_Lobby_SendInviteOptions o{};
    o.ApiVersion=EOS_LOBBY_SENDINVITE_API_LATEST; o.LocalUserId=me;
    o.LobbyId=lobbyId.c_str(); o.TargetUserId=player;
    EOS_Lobby_SendInvite(lobby,&o,reinterpret_cast<void*>(inviteAttempt),invited);
    emit("offers:"+std::to_string(guests.size()));
    return true;
}
void EOS_CALL kicked(const EOS_Lobby_KickMemberCallbackInfo* r) {
    if (current(r->ClientData) && r->ResultCode!=EOS_EResult::EOS_Success) fail();
}
bool verifyRoster() {
    if (lobbyId.empty() || !me) return false;
    EOS_Lobby_CopyLobbyDetailsHandleOptions copy{};
    copy.ApiVersion=EOS_LOBBY_COPYLOBBYDETAILSHANDLE_API_LATEST;
    copy.LocalUserId=me; copy.LobbyId=lobbyId.c_str();
    EOS_HLobbyDetails details=nullptr;
    if (EOS_Lobby_CopyLobbyDetailsHandle(lobby,&copy,&details)!=EOS_EResult::EOS_Success || !details) return false;
    EOS_LobbyDetails_GetMemberCountOptions count{};
    count.ApiVersion=EOS_LOBBYDETAILS_GETMEMBERCOUNT_API_LATEST;
    EOS_LobbyDetails_GetLobbyOwnerOptions owner{};
    owner.ApiVersion=EOS_LOBBYDETAILS_GETLOBBYOWNER_API_LATEST;
    auto host=EOS_LobbyDetails_GetLobbyOwner(details,&owner);
    auto n=EOS_LobbyDetails_GetMemberCount(details,&count);
    // Accept migration only to an existing, authenticated seat. Never admit
    // a new identity during the handover, even if a stale offer exists.
    const auto oldHost=peers[1];
    const bool migrated=stationSeats==30 && oldHost && oldHost!=host && slot(host)>1;
    bool ok=n>=1 && n<=stationSeats && host && (host==(joining?target:me) || migrated);
    std::vector<std::pair<std::string,EOS_ProductUserId>> sorted;
    int before=guests.size();
    guests.expire(Clock::now());
    for (unsigned i=0;ok && i<n;i++) {
        EOS_LobbyDetails_GetMemberByIndexOptions read{};
        read.ApiVersion=EOS_LOBBYDETAILS_GETMEMBERBYINDEX_API_LATEST;
        read.MemberIndex=i;
        auto id=EOS_LobbyDetails_GetMemberByIndex(details,&read);
        char name[EOS_PRODUCTUSERID_MAX_LENGTH+1]={}; int32_t len=sizeof(name);
        ok=id && EOS_ProductUserId_IsValid(id) &&
           EOS_ProductUserId_ToString(id,name,&len)==EOS_EResult::EOS_Success;
        if (!ok) break;
        if (migrated && (!slot(id) || id==oldHost)) { ok=false; break; }
        // A cancelled, stale or guest-issued offer must never open a game channel.
        if (host==me && id!=host && !slot(id) && !guests.arriving(id)) {
            EOS_Lobby_KickMemberOptions kick{};
            kick.ApiVersion=EOS_LOBBY_KICKMEMBER_API_LATEST;
            kick.LobbyId=lobbyId.c_str(); kick.LocalUserId=me; kick.TargetUserId=id;
            EOS_Lobby_KickMember(lobby,&kick,context(),kicked);
            continue;
        }
        sorted.emplace_back(id==host?"":name,id);
    }
    EOS_LobbyDetails_Release(details);
    if (!ok) return false;
    std::sort(sorted.begin(),sorted.end(),[](auto& a,auto& b){ return a.first<b.first; });
    decltype(peers) fresh{};
    int index=0,local=0;
    uint32_t tag=2166136261u;
    for (unsigned char c:lobbyId) tag=(tag^c)*16777619u;
    for (const auto& pair:sorted) {
        if (index && fresh[index]==pair.second) return false;
        for (unsigned char c:pair.first) tag=(tag^c)*16777619u;
        fresh[++index]=pair.second;
        if (pair.second==me) local=index;
        guests.admit(pair.second);
    }
    if (!local || fresh[1]!=host) return false;
    if (fresh==peers) {
        if (before!=guests.size()) emit("offers:"+std::to_string(guests.size()));
        return true;
    }
#ifdef BAGA_RTC
    leaveVoice();
#endif
    if (migrated) {
        guests={};
        joining=host!=me;
        target=joining?host:nullptr;
    }
    peers=fresh;
    world=index>1?((tag&0x7fffffffu)|1u):0;
    std::string event="roster:"+std::to_string(local)+":"+std::to_string(world)+":"+std::to_string(index);
    for (int i=1;i<=index;++i) {
        auto it=std::find(aliases.begin(),aliases.end(),peers[i]);
        if (it==aliases.end()) {
            if (aliases.size()>=128) return false;
            aliases.push_back(peers[i]);
            it=aliases.end()-1;
        }
        event+=":"+std::to_string(1+(it-aliases.begin()));
    }
    emit(event);
    if (host==me) emit("offers:"+std::to_string(guests.size()));
    return true;
}
