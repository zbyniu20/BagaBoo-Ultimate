// Only two adult test accounts. The entitlement and private EOS deployment are
// independent prerequisites. No peer can grant another peer a permanent role.
using Clock=std::chrono::steady_clock;
Clock::time_point deadline{}, nextOffer{};
EOS_ProductUserId target=nullptr;
bool joining=false;
uint32_t world=0;
bool expired() { return Clock::now()>=deadline; }
void resetPair() {
    detachAudio(); peers.fill(nullptr);
    joining=false; target=nullptr; world=0; deadline={};
}
void EOS_CALL invited(const EOS_Lobby_SendInviteCallbackInfo* r) {
    if (!current(r->ClientData)) return;
    if (r->ResultCode!=EOS_EResult::EOS_Success) fail();
}
bool offer(const std::string& id) {
    if (lobbyId.empty() || peers[1]!=me || target || world || Clock::now()<nextOffer ||
        id.size()!=32 || id.find_first_not_of("0123456789abcdefABCDEF")!=std::string::npos) return false;
    auto player=EOS_ProductUserId_FromString(id.c_str());
    if (!player || player==me || !EOS_ProductUserId_IsValid(player)) return false;
    target=player; deadline=Clock::now()+std::chrono::seconds(10);
    EOS_Lobby_SendInviteOptions o{};
    o.ApiVersion=EOS_LOBBY_SENDINVITE_API_LATEST; o.LocalUserId=me;
    o.LobbyId=lobbyId.c_str(); o.TargetUserId=target;
    EOS_Lobby_SendInvite(lobby,&o,context(),invited);
    return true;
}
bool verifyRoster() {
    if (lobbyId.empty() || !target || (!world && expired())) return false;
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
    bool ok=EOS_LobbyDetails_GetMemberCount(details,&count)==2 && host==(joining?target:me);
    bool local=false,other=false;
    for (unsigned i=0;ok && i<2;i++) {
        EOS_LobbyDetails_GetMemberByIndexOptions read{};
        read.ApiVersion=EOS_LOBBYDETAILS_GETMEMBERBYINDEX_API_LATEST;
        read.MemberIndex=i;
        auto id=EOS_LobbyDetails_GetMemberByIndex(details,&read);
        local|=id==me; other|=id==target;
    }
    EOS_LobbyDetails_Release(details);
    if (!ok || !local || !other) return false;
    if (world) return true;
    peers[1]=host; peers[2]=joining?me:target;
    // A fresh lobby per pair. This tag only discards stale packets, never authenticates.
    world=2166136261u;
    for (unsigned char c:lobbyId) world=(world^c)*16777619u;
    world=(world&0x7fffffffu)|1u;
    emit(std::string(joining?"pair:2:":"pair:1:")+std::to_string(world));
    return true;
}
