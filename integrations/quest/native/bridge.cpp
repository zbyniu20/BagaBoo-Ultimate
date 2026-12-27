// Private build only. Requires the licensed Android SDK headers and binaries.
// The application never prints a user id, credential, invitation or callback payload.
#include <jni.h>
#include <OVR_Platform.h>
#include <eos_sdk.h>
#include <eos_android.h>
#include <eos_connect.h>
#include <eos_lobby.h>
#include <eos_p2p.h>
#ifdef BAGA_PDS
#include <eos_playerdatastorage.h>
#endif
#ifdef BAGA_RTC
#include <eos_rtc.h>
#include <eos_rtc_audio.h>
#endif
#include "guest_list.hpp"
#include <chrono>
#include <mutex>
#include <array>
#include <algorithm>
#include <cstring>
#include <cstdint>
#include <deque>
#include <string>
#include <vector>

namespace {
EOS_HPlatform platform = nullptr;
EOS_HConnect connectApi = nullptr;
EOS_HLobby lobby = nullptr;
EOS_HP2P transport = nullptr;
EOS_ProductUserId me = nullptr;
EOS_NotificationId expiry = EOS_INVALID_NOTIFICATIONID;
EOS_NotificationId invites = EOS_INVALID_NOTIFICATIONID;
EOS_NotificationId changes = EOS_INVALID_NOTIFICATIONID;
EOS_NotificationId connections = EOS_INVALID_NOTIFICATIONID;
std::array<std::string,6> config;
std::string cachePath, lobbyId, inviteId;
std::deque<std::string> events;
std::array<EOS_ProductUserId,31> peers{};
EOS_P2P_SocketId socketId{};
ovrRequest request = 0;
ovrID user = 0;
int serial = -1;
bool inspectOnly=false;
bool initialized=false, metaReady=false, creating=false, logged=false;
enum Step { OFF, ENTITLED, USER, PROOF, LOGIN, NEW_USER, READY };
Step step=OFF;
void* context() { return reinterpret_cast<void*>(static_cast<intptr_t>(serial)); }
bool current(void* data) { return platform && serial>0 && context()==data; }
void emit(const std::string& msg) { if (events.size()<96) events.push_back(msg); }
void resetPair();
ovrRequest pollAccount=0;
uint64_t checkAt=0, checkDue=0;
void fail() { resetPair(); step=OFF; events.clear(); emit("denied"); }
void zero(std::string &value) { std::fill(value.begin(),value.end(),0); value.clear(); }
std::string str(JNIEnv *env,jstring s) {
    if (!s) return {};
    const char* c=env->GetStringUTFChars(s,nullptr);
    if (!c) return {};
    std::string out(c);
    env->ReleaseStringUTFChars(s,c);
    return out;
}
void ready(EOS_ProductUserId id) {
    if (!id || !EOS_ProductUserId_IsValid(id) || (me && me!=id)) { fail(); return; }
    me=id; logged=true;
    emit(step==NEW_USER?"created":"login");
    step=READY;
}
void EOS_CALL created(const EOS_Connect_CreateUserCallbackInfo *r) {
    if (!current(r->ClientData) || step!=NEW_USER) return;
    if (r->ResultCode==EOS_EResult::EOS_Success) ready(r->LocalUserId); else fail();
}
void EOS_CALL login(const EOS_Connect_LoginCallbackInfo *r) {
    if (!current(r->ClientData) || step!=LOGIN) return;
    if (r->ResultCode==EOS_EResult::EOS_Success) { ready(r->LocalUserId); return; }
    if (r->ResultCode!=EOS_EResult::EOS_InvalidUser || !r->ContinuanceToken || creating || logged) { fail(); return; }
    creating=true; step=NEW_USER;
    emit("invalid_user");
    EOS_Connect_CreateUserOptions opt{};
    opt.ApiVersion=EOS_CONNECT_CREATEUSER_API_LATEST;
    opt.ContinuanceToken=r->ContinuanceToken;
    EOS_Connect_CreateUser(connectApi,&opt,context(),created);
}
void EOS_CALL expiring(const EOS_Connect_AuthExpirationCallbackInfo *r) {
    if (!current(r->ClientData) || r->LocalUserId!=me || step!=READY) return;
    // Leave the room before refreshing. Require explicit re-entry after renewal.
    emit("renew");
}
void metaTick() {
    const uint64_t now=std::chrono::duration_cast<std::chrono::milliseconds>(
        std::chrono::steady_clock::now().time_since_epoch()).count();
    if (step==READY && !pollAccount && now>=checkAt) {
        pollAccount=ovr_User_GetLoggedInUser();
        checkDue=now+5000;
        if (!pollAccount) { fail(); return; }
    }
    if (pollAccount && now>=checkDue) { pollAccount=0; fail(); return; }
    for (int i=0;i<32;++i) {
        auto msg=ovr_PopMessage();
        if (!msg) break;
        if (pollAccount && ovr_Message_GetRequestID(msg)==pollAccount) {
            pollAccount=0; checkAt=now+4000;
            auto currentUser=ovr_Message_IsError(msg)?nullptr:ovr_Message_GetUser(msg);
            if (!currentUser || ovr_User_GetID(currentUser)!=user) fail();
        } else if (request && ovr_Message_GetRequestID(msg)==request) {
            request=0;
            if (ovr_Message_IsError(msg)) fail();
            else if (step==ENTITLED) {
                emit("entitlement"); step=USER;
                request=ovr_User_GetLoggedInUser();
            } else if (step==USER) {
                auto account=ovr_Message_GetUser(msg);
                ovrID id=account?ovr_User_GetID(account):0;
                if (!id || (user && id!=user)) fail();
                else if (inspectOnly) { user=id; step=OFF; emit("account"); }
                else { user=id; step=PROOF; request=ovr_User_GetUserProof(); }
            } else if (step==PROOF) {
                auto proof=ovr_Message_GetUserProof(msg);
                const char* nonce=proof?ovr_UserProof_GetNonce(proof):nullptr;
                if (!nonce || !*nonce) fail();
                else {
                    std::string token=std::to_string(user)+"|"+nonce;
                    EOS_Connect_Credentials cred{};
                    cred.ApiVersion=EOS_CONNECT_CREDENTIALS_API_LATEST;
                    cred.Type=EOS_EExternalCredentialType::EOS_ECT_OCULUS_USERID_NONCE;
                    cred.Token=token.c_str();
                    EOS_Connect_LoginOptions opts{};
                    opts.ApiVersion=EOS_CONNECT_LOGIN_API_LATEST;
                    opts.Credentials=&cred;
                    step=LOGIN; emit("proof");
                    EOS_Connect_Login(connectApi,&opts,context(),login);
                    zero(token);
                }
            }
        }
        ovr_FreeMessage(msg);
    }
}
int slot(EOS_ProductUserId id) {
    if (!id) return 0;
    for (int i=1;i<=30;++i) if (peers[i]==id) return i;
    return 0;
}
#include "voice.inc"
#include "pair.inc"
void EOS_CALL incoming(const EOS_P2P_OnIncomingConnectionRequestInfo* r) {
    if (!current(r->ClientData) || r->LocalUserId!=me || !world || r->RemoteUserId==me || !slot(r->RemoteUserId) ||
        lobbyId.empty() || !r->SocketId || strcmp(r->SocketId->SocketName,socketId.SocketName)) return;
    EOS_P2P_AcceptConnectionOptions opt{};
    opt.ApiVersion=EOS_P2P_ACCEPTCONNECTION_API_LATEST;
    opt.LocalUserId=me; opt.RemoteUserId=r->RemoteUserId; opt.SocketId=&socketId;
    EOS_P2P_AcceptConnection(transport,&opt);
}
void EOS_CALL onInvite(const EOS_Lobby_LobbyInviteReceivedCallbackInfo* r) {
    if (!current(r->ClientData) || me!=r->LocalUserId || !r->InviteId || !inviteId.empty() || !lobbyId.empty()) return;
    if (!r->TargetUserId || r->TargetUserId==me || step!=READY || joining || Clock::now()<nextOffer) return;
    target=r->TargetUserId; inviteId=r->InviteId;
    deadline=Clock::now()+std::chrono::seconds(10); emit("invite");
}
void EOS_CALL changed(const EOS_Lobby_LobbyMemberStatusReceivedCallbackInfo* r) {
    if (!current(r->ClientData) || !r->LobbyId || lobbyId!=r->LobbyId) return;
    // Collapse a burst of simultaneous joins into one consistent view after Tick.
    if (r->TargetUserId==me && r->CurrentStatus!=EOS_ELobbyMemberStatus::EOS_LMS_JOINED &&
        !(stationSeats==30 && r->CurrentStatus==EOS_ELobbyMemberStatus::EOS_LMS_PROMOTED)) fail();
    else dirtyRoster=true;
}
void EOS_CALL made(const EOS_Lobby_CreateLobbyCallbackInfo* r) {
    if (!current(r->ClientData) || step!=READY || !joining || !lobbyId.empty()) return;
    if (r->ResultCode!=EOS_EResult::EOS_Success || !r->LobbyId) { fail(); return; }
    joining=false; lobbyId=r->LobbyId; peers[1]=me; emit("lobby");
}
void EOS_CALL joined(const EOS_Lobby_JoinLobbyCallbackInfo* r) {
    if (!current(r->ClientData) || step!=READY || !joining || !lobbyId.empty()) return;
    if (r->ResultCode==EOS_EResult::EOS_Lobby_TooManyPlayers) { resetPair(); emit("full"); return; }
    if (r->ResultCode!=EOS_EResult::EOS_Success || !r->LobbyId) { fail(); return; }
    lobbyId=r->LobbyId; dirtyRoster=true;
}
void EOS_CALL left(const EOS_Lobby_LeaveLobbyCallbackInfo*) {}
void EOS_CALL rejected(const EOS_Lobby_RejectInviteCallbackInfo*) {}
void leave() {
    resetPair();
    if (transport && me) {
        EOS_P2P_CloseConnectionsOptions p{};
        p.ApiVersion=EOS_P2P_CLOSECONNECTIONS_API_LATEST;
        p.LocalUserId=me; p.SocketId=&socketId;
        EOS_P2P_CloseConnections(transport,&p);
    }
    if (!lobbyId.empty() && lobby && me) {
        EOS_Lobby_LeaveLobbyOptions o{};
        o.ApiVersion=EOS_LOBBY_LEAVELOBBY_API_LATEST;
        o.LocalUserId=me; o.LobbyId=lobbyId.c_str();
        EOS_Lobby_LeaveLobby(lobby,&o,nullptr,left);
    }
    zero(lobbyId); zero(inviteId);
}
bool createLobby() {
    if (!lobbyId.empty() || !inviteId.empty() || joining || !me) return false;
    joining=true;
    EOS_Lobby_CreateLobbyOptions o{};
    o.ApiVersion=EOS_LOBBY_CREATELOBBY_API_LATEST;
    o.LocalUserId=me; o.MaxLobbyMembers=stationSeats;
    o.PermissionLevel=EOS_ELobbyPermissionLevel::EOS_LPL_INVITEONLY;
    o.bDisableHostMigration=stationSeats==30 ? EOS_FALSE : EOS_TRUE; o.bEnableJoinById=EOS_FALSE;
    o.bAllowInvites=EOS_TRUE; o.bPresenceEnabled=EOS_FALSE;
    o.BucketId=stationBucket;
#ifdef BAGA_RTC
    o.bEnableRTCRoom=EOS_TRUE; o.LocalRTCOptions=&localRTC;
    o.RTCRoomJoinActionType=EOS_ELobbyRTCRoomJoinActionType::EOS_LRRJAT_ManualJoin;
#else
    o.bEnableRTCRoom=EOS_FALSE;
#endif
    EOS_Lobby_CreateLobby(lobby,&o,context(),made);
    return true;
}
bool answerInvite(bool accept) {
    if (!lobbyId.empty() || inviteId.empty() || !me) return false;
    if (!accept || expired()) {
        EOS_Lobby_RejectInviteOptions reject{};
        reject.ApiVersion=EOS_LOBBY_REJECTINVITE_API_LATEST;
        reject.LocalUserId=me; reject.InviteId=inviteId.c_str();
        EOS_Lobby_RejectInvite(lobby,&reject,nullptr,rejected);
        zero(inviteId); resetPair(); nextOffer=Clock::now(); return !accept;
    }
    EOS_Lobby_CopyLobbyDetailsHandleByInviteIdOptions copy{};
    copy.ApiVersion=EOS_LOBBY_COPYLOBBYDETAILSHANDLEBYINVITEID_API_LATEST;
    copy.InviteId=inviteId.c_str();
    EOS_HLobbyDetails details=nullptr;
    auto result=EOS_Lobby_CopyLobbyDetailsHandleByInviteId(lobby,&copy,&details);
    zero(inviteId);
    if (result!=EOS_EResult::EOS_Success || !details) return false;
    EOS_LobbyDetails_CopyInfoOptions read{};
    read.ApiVersion=EOS_LOBBYDETAILS_COPYINFO_API_LATEST;
    EOS_LobbyDetails_Info* info=nullptr;
    bool ok=EOS_LobbyDetails_CopyInfo(details,&read,&info)==EOS_EResult::EOS_Success && info &&
        !info->bAllowJoinById && info->PermissionLevel==EOS_ELobbyPermissionLevel::EOS_LPL_INVITEONLY && info->MaxMembers==stationSeats && info->LobbyOwnerUserId==target &&
        info->BucketId && !strcmp(info->BucketId,stationBucket);
#ifdef BAGA_RTC
    ok=ok && info->bRTCRoomEnabled;
#else
    ok=ok && !info->bRTCRoomEnabled;
#endif
    if (info && info->AvailableSlots==0) { ok=false; emit("full"); }
    else if (!ok) emit("upgrade");
    if (info) EOS_LobbyDetails_Info_Release(info);
    if (ok) {
        EOS_Lobby_JoinLobbyOptions j{};
        j.ApiVersion=EOS_LOBBY_JOINLOBBY_API_LATEST;
        j.LocalUserId=me; j.LobbyDetailsHandle=details; j.bPresenceEnabled=EOS_FALSE;
#ifdef BAGA_RTC
        j.LocalRTCOptions=&localRTC;
        j.RTCRoomJoinActionType=EOS_ELobbyRTCRoomJoinActionType::EOS_LRRJAT_ManualJoin;
#endif
        // The user answered in time. Stop testing the invitation timer
        // while the SDK is completing the already accepted join.
        deadline=Clock::now()+std::chrono::seconds(12);
        joining=true;
        EOS_Lobby_JoinLobby(lobby,&j,context(),joined);
    }
    EOS_LobbyDetails_Release(details);
    if (!ok) resetPair();
    return true;
}
bool storageOnly=false;
#ifdef BAGA_PDS
#include "storage.inc"
#endif
void closeAll() {
    storageOnly=false;
    serial=-1;
#ifdef BAGA_PDS
    release30();
#endif
    inspectOnly=false; request=0; pollAccount=0; checkAt=0; step=OFF;
    if (platform) {
        if (expiry) EOS_Connect_RemoveNotifyAuthExpiration(connectApi,expiry);
        if (invites) EOS_Lobby_RemoveNotifyLobbyInviteReceived(lobby,invites);
        if (changes) EOS_Lobby_RemoveNotifyLobbyMemberStatusReceived(lobby,changes);
        if (connections) EOS_P2P_RemoveNotifyPeerConnectionRequest(transport,connections);
        leave();
        EOS_Platform_Tick(platform);
        EOS_Platform_Release(platform);
    }
    platform=nullptr; connectApi=nullptr; lobby=nullptr; transport=nullptr;
    events.clear(); me=nullptr; user=0; creating=false; logged=false;
    expiry=invites=changes=connections=0;
    for (auto& v:config) zero(v);
}
}
#define API(name) Java_game_bagaboo_quest_BagaQuest_##name
extern "C" JNIEXPORT jboolean JNICALL API(open)(JNIEnv* env,jobject,jobject ctx,jint ticket,jstring path,jobjectArray values,jboolean inspect) {
    if (platform || ticket<1) return false;
    const auto count=env->GetArrayLength(values);
    if (count!=6 && (count!=7 || inspect)) return false;
    storageOnly=count==7;
#ifndef BAGA_PDS
    if (storageOnly) return false;
#endif
    serial=ticket; inspectOnly=inspect;
    for (int i=0;i<6;++i) {
        auto s=static_cast<jstring>(env->GetObjectArrayElement(values,i));
        config[i]=str(env,s); env->DeleteLocalRef(s);
        if (config[i].empty()) return false;
    }
    cachePath=str(env,path);
    if (!metaReady) {
        metaReady=ovr_PlatformInitializeAndroid(config[0].c_str(),ctx,env)==ovrPlatformInitialize_Success;
        if (!metaReady) return false;
    }
    if (inspectOnly) {
        step=ENTITLED; request=ovr_Entitlement_GetIsViewerEntitled(); return request!=0;
    }
    if (!initialized) {
        EOS_Android_InitializeOptions android{};
        android.ApiVersion=EOS_ANDROID_INITIALIZEOPTIONS_API_LATEST;
        android.OptionalInternalDirectory=cachePath.c_str();
        EOS_InitializeOptions init{};
        init.ApiVersion=EOS_INITIALIZE_API_LATEST;
        init.ProductName="BagaBooUltimate"; init.ProductVersion="26.2.0";
        init.SystemInitializeOptions=&android;
        initialized=EOS_Initialize(&init)==EOS_EResult::EOS_Success;
        if (!initialized) return false;
    }
    EOS_Platform_Options p{};
    p.ApiVersion=EOS_PLATFORM_OPTIONS_API_LATEST; p.ProductId=config[1].c_str();
    p.SandboxId=config[2].c_str(); p.DeploymentId=config[3].c_str();
    p.ClientCredentials.ClientId=config[4].c_str(); p.ClientCredentials.ClientSecret=config[5].c_str();
    p.bIsServer=EOS_FALSE; p.CacheDirectory=cachePath.c_str();
#ifdef BAGA_RTC
    platformRTC.ApiVersion=EOS_PLATFORM_RTCOPTIONS_API_LATEST;
    p.RTCOptions=&platformRTC;
    localRTC.ApiVersion=EOS_LOBBY_LOCALRTCOPTIONS_API_LATEST;
    localRTC.bUseManualAudioInput=EOS_TRUE; localRTC.bUseManualAudioOutput=EOS_TRUE;
#endif
    std::string encryption;
    if (storageOnly) {
        auto key=static_cast<jstring>(env->GetObjectArrayElement(values,6));
        encryption=str(env,key);
        env->DeleteLocalRef(key);
        if (encryption.size()!=64 || encryption.find_first_not_of("0123456789abcdefABCDEF")!=std::string::npos) {
            zero(encryption); return false;
        }
        p.EncryptionKey=encryption.c_str();
    }
    platform=EOS_Platform_Create(&p);
    zero(encryption);
    if (!platform) return false;
    connectApi=EOS_Platform_GetConnectInterface(platform);
    if (storageOnly) {
        if (!connectApi) return false;
        step=ENTITLED;
        request=ovr_Entitlement_GetIsViewerEntitled();
        return request!=0;
    }
    lobby=EOS_Platform_GetLobbyInterface(platform);
    transport=EOS_Platform_GetP2PInterface(platform);
    if (!connectApi || !lobby || !transport) return false;
    EOS_P2P_SetRelayControlOptions relay{};
    relay.ApiVersion=EOS_P2P_SETRELAYCONTROL_API_LATEST; relay.RelayControl=EOS_ERelayControl::EOS_RC_ForceRelays;
    if (EOS_P2P_SetRelayControl(transport,&relay)!=EOS_EResult::EOS_Success) return false;
    socketId.ApiVersion=EOS_P2P_SOCKETID_API_LATEST;
    strcpy(socketId.SocketName,"BagaParty26");
    EOS_Connect_AddNotifyAuthExpirationOptions exp{};
    exp.ApiVersion=EOS_CONNECT_ADDNOTIFYAUTHEXPIRATION_API_LATEST;
    expiry=EOS_Connect_AddNotifyAuthExpiration(connectApi,&exp,context(),expiring);
    EOS_Lobby_AddNotifyLobbyInviteReceivedOptions inv{};
    inv.ApiVersion=EOS_LOBBY_ADDNOTIFYLOBBYINVITERECEIVED_API_LATEST;
    invites=EOS_Lobby_AddNotifyLobbyInviteReceived(lobby,&inv,context(),onInvite);
    EOS_Lobby_AddNotifyLobbyMemberStatusReceivedOptions change{};
    change.ApiVersion=EOS_LOBBY_ADDNOTIFYLOBBYMEMBERSTATUSRECEIVED_API_LATEST;
    changes=EOS_Lobby_AddNotifyLobbyMemberStatusReceived(lobby,&change,context(),changed);
    if (!expiry || !invites || !changes) return false;
    step=ENTITLED;
    request=ovr_Entitlement_GetIsViewerEntitled();
    return request!=0;
}
extern "C" JNIEXPORT jstring JNICALL API(pump)(JNIEnv* env,jobject,jint ticket) {
    if ((!platform && !inspectOnly) || ticket!=serial) return env->NewStringUTF("");
    metaTick(); if (platform) EOS_Platform_Tick(platform);
    if (logged && EOS_Connect_GetLoginStatus(connectApi,me)!=EOS_ELoginStatus::EOS_LS_LoggedIn && step==READY) fail();
    if (!storageOnly && logged && step==READY && !connections) {
        EOS_P2P_AddNotifyPeerConnectionRequestOptions o{};
        o.ApiVersion=EOS_P2P_ADDNOTIFYPEERCONNECTIONREQUEST_API_LATEST;
        o.LocalUserId=me; o.SocketId=&socketId;
        connections=EOS_P2P_AddNotifyPeerConnectionRequest(transport,&o,context(),incoming);
        if (!connections) fail();
    }
    if (step==READY && dirtyRoster) {
        dirtyRoster=false;
        if (!verifyRoster()) fail();
    }
    int pendingBefore=guests.size();
    guests.expire(Clock::now());
    if (pendingBefore!=guests.size()) emit("offers:"+std::to_string(guests.size()));
    if (step==READY && target && !world && expired()) {
        nextOffer=Clock::now();
        if (!inviteId.empty()) { answerInvite(false); emit("expired"); }
        else fail(); // a late acceptance must never revive the same lobby
    }
#ifdef BAGA_RTC
    if (step==READY && world) pollVoice();
#endif
    if (events.empty()) return env->NewStringUTF("");
    auto event=events.front(); events.pop_front();
    return env->NewStringUTF(event.c_str());
}
extern "C" JNIEXPORT jboolean JNICALL API(dispatch)(JNIEnv *env,jobject,jint ticket,jint op,jint index,jbyteArray data) {
    if (storageOnly || !platform || serial!=ticket || step!=READY || index<0 || index>30) return false;
    if (op==1) return createLobby();
    if (op==2 || op==3) return answerInvite(op==2);
    if (op==4) { leave(); return true; }
    if (op==9) {
        leave(); events.clear(); pollAccount=0; checkAt=0; step=ENTITLED; request=ovr_Entitlement_GetIsViewerEntitled(); return request!=0;
    }
    if (op==10 && data && env->GetArrayLength(data)==32) {
        char id[32]; env->GetByteArrayRegion(data,0,32,reinterpret_cast<jbyte*>(id));
        return offer(std::string(id,32));
    }
    if (op==14 && me==peers[1] && !lobbyId.empty()) {
        guests={}; emit("offers:0"); return true;
    }
    if (!world || lobbyId.empty()) return false;
#ifdef BAGA_RTC
    if (op==7) { microphone=voiceState==VoiceState::Listening && rtc && rendered; return microphone; }
    if (op==8) { microphone=false; return true; }
    if (op==11) return joinVoice(index);
    if (op==12) { leaveVoice(); return true; }
    if (op==13) return sendAudio(env,data);
#endif
    if ((op!=5 && op!=6) || !peers[index] || peers[index]==me) return false;
    auto size=env->GetArrayLength(data);
    if (size<1 || size>1100) return false;
    std::array<unsigned char,1100> bytes{};
    env->GetByteArrayRegion(data,0,size,reinterpret_cast<jbyte*>(bytes.data()));
    EOS_P2P_SendPacketOptions o{};
    o.ApiVersion=EOS_P2P_SENDPACKET_API_LATEST;
    o.LocalUserId=me; o.RemoteUserId=peers[index]; o.SocketId=&socketId;
    o.Channel=op-5; o.Data=bytes.data(); o.DataLengthBytes=size;
    o.Reliability=op==5?EOS_EPacketReliability::EOS_PR_UnreliableUnordered:EOS_EPacketReliability::EOS_PR_ReliableOrdered;
    // Queue the initial handshake while the relay connects. Stale poses
    // are discarded by the generation and sequence checks in packet.gd.
    o.bAllowDelayedDelivery=EOS_TRUE;
    o.bDisableAutoAcceptConnection=EOS_TRUE;
    return EOS_P2P_SendPacket(transport,&o)==EOS_EResult::EOS_Success;
}
extern "C" JNIEXPORT jbyteArray JNICALL API(readFrame)(JNIEnv* env,jobject,jint ticket,jboolean sound) {
    if (!platform || step!=READY || ticket!=serial || !world) return nullptr;
    if (sound) {
#ifdef BAGA_RTC
        std::vector<unsigned char> input;
        {
            std::lock_guard<std::mutex> guard(audioLock);
            if (!audioSerial || audioFrames.empty()) return nullptr;
            input.swap(audioFrames.front());
            audioFrames.pop_front();
        }
        auto f=playback(input);
        auto out=env->NewByteArray(f.size());
        if (!out) return nullptr;
        env->SetByteArrayRegion(out,0,f.size(),reinterpret_cast<const jbyte*>(f.data()));
        return out;
#else
        return nullptr;
#endif
    }
    EOS_P2P_ReceivePacketOptions o{};
    o.ApiVersion=EOS_P2P_RECEIVEPACKET_API_LATEST; o.LocalUserId=me;
    std::array<jbyte,1172> data{}; o.MaxDataSizeBytes=data.size()-2;
    EOS_ProductUserId from=nullptr; EOS_P2P_SocketId socket{}; uint8_t channel=0; uint32_t n=0;
    if (EOS_P2P_ReceivePacket(transport,&o,&from,&socket,&channel,data.data()+2,&n)!=EOS_EResult::EOS_Success ||
        n>1100 || !n || channel>1 || !slot(from) || from==me || strcmp(socket.SocketName,socketId.SocketName)) return nullptr;
    data[0]=slot(from); data[1]=channel;
    auto out=env->NewByteArray(n+2); env->SetByteArrayRegion(out,0,n+2,data.data()); return out;
}
extern "C" JNIEXPORT void JNICALL API(shutdown)(JNIEnv*,jobject) { closeAll(); }
extern "C" JNIEXPORT void JNICALL JNI_OnUnload(JavaVM*,void*) {
    closeAll();
    if (initialized) EOS_Shutdown();
    initialized=false;
}
extern "C" JNIEXPORT jstring JNICALL API(localCode)(JNIEnv* env,jobject,jint ticket) {
    if (ticket==serial && inspectOnly && step==OFF && user)
        return env->NewStringUTF(std::to_string(user).c_str());
    char out[EOS_PRODUCTUSERID_MAX_LENGTH+1]={}; int32_t n=sizeof(out);
    if (ticket!=serial || step!=READY || !me || !lobbyId.empty() ||
        EOS_ProductUserId_ToString(me,out,&n)!=EOS_EResult::EOS_Success) return env->NewStringUTF("");
    return env->NewStringUTF(out);
}
extern "C" JNIEXPORT jboolean JNICALL API(connected)(JNIEnv*,jobject,jint ticket) {
    return ticket==serial && step==READY && logged && me && connectApi &&
        EOS_Connect_GetLoginStatus(connectApi,me)==EOS_ELoginStatus::EOS_LS_LoggedIn;
}

#ifdef BAGA_PDS
extern "C" JNIEXPORT jboolean JNICALL API(startStorage)(JNIEnv *env,jobject,jint ticket,jbyteArray data) {
    if (ticket!=serial || !storageOnly || !data || !logged) return false;
    const auto size=env->GetArrayLength(data);
    if (size<0 || static_cast<size_t>(size)>cap30) return false;
    std::vector<uint8_t> input(size);
    if (size) env->GetByteArrayRegion(data,0,size,reinterpret_cast<jbyte*>(input.data()));
    return !env->ExceptionCheck() && begin30(std::move(input));
}
extern "C" JNIEXPORT jbyteArray JNICALL API(takeStorage)(JNIEnv *env,jobject,jint ticket) {
    if (ticket!=serial || step!=READY || !storageOnly || io30!=IO30::ready) return nullptr;
    auto data=env->NewByteArray(bytes30.size());
    if (data) env->SetByteArrayRegion(data,0,bytes30.size(),reinterpret_cast<const jbyte*>(bytes30.data()));
    release30();
    return data;
}
#endif
