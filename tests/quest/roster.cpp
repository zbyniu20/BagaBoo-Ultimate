// Unit doubles only. Compile the actual offer and roster logic without the
// vendor ABI. No SDK headers, credentials, accounts or network connections.
#include <algorithm>
#include <cassert>
#include <cstring>
#include <iostream>
#include <string>
#include <vector>
#include "../../integrations/quest/native/guest_list.hpp"
#define EOS_CALL
using EOS_ProductUserId=const char*;
using EOS_HLobbyDetails=void*;
enum class EOS_EResult { EOS_Success, Error };
struct Result { void* ClientData; EOS_EResult ResultCode; };
using EOS_Lobby_SendInviteCallbackInfo=Result;
using EOS_Lobby_KickMemberCallbackInfo=Result;
struct Options {
    int ApiVersion;
    unsigned MemberIndex;
    const char* LobbyId;
    EOS_ProductUserId LocalUserId, TargetUserId;
};
using EOS_Lobby_SendInviteOptions=Options;
using EOS_Lobby_CopyLobbyDetailsHandleOptions=Options;
using EOS_Lobby_KickMemberOptions=Options;
using EOS_LobbyDetails_GetMemberCountOptions=Options;
using EOS_LobbyDetails_GetMemberByIndexOptions=Options;
using EOS_LobbyDetails_GetLobbyOwnerOptions=Options;
const int EOS_LOBBY_SENDINVITE_API_LATEST=1, EOS_LOBBY_COPYLOBBYDETAILSHANDLE_API_LATEST=1,
    EOS_LOBBYDETAILS_GETMEMBERCOUNT_API_LATEST=1, EOS_LOBBYDETAILS_GETLOBBYOWNER_API_LATEST=1,
    EOS_LOBBYDETAILS_GETMEMBERBYINDEX_API_LATEST=1, EOS_LOBBY_KICKMEMBER_API_LATEST=1,
    EOS_PRODUCTUSERID_MAX_LENGTH=32;
std::array<std::string,8> names;
std::array<EOS_ProductUserId,31> peers{};
std::vector<EOS_ProductUserId> members;
std::vector<std::string> events;
std::string lobbyId="local";
int lobby, kicks, errors;
EOS_ProductUserId me, owner;
void* attempt;
EOS_ProductUserId id(int n){return names[n].c_str();}
EOS_ProductUserId EOS_ProductUserId_FromString(const char* x) {
    for(auto& v:names) if(v==x) return v.c_str();
    return nullptr;
}
bool EOS_ProductUserId_IsValid(EOS_ProductUserId x){return x!=nullptr;}
EOS_EResult EOS_ProductUserId_ToString(EOS_ProductUserId x,char* out,int32_t* n){
    assert(strlen(x)<size_t(*n));
    strcpy(out,x);
    return EOS_EResult::EOS_Success;
}
void* context(){return &lobby;}
bool current(void* c){return c==context();}
void fail(){++errors;}
void detachAudio(){}
void emit(const std::string& e){events.push_back(e);}
int slot(EOS_ProductUserId v){for(int i=1;i<=6;++i) if(peers[i]==v) return i;return 0;}
EOS_EResult EOS_Lobby_CopyLobbyDetailsHandle(int,Options*,void** d){*d=context();return EOS_EResult::EOS_Success;}
void EOS_LobbyDetails_Release(void*){}
EOS_ProductUserId EOS_LobbyDetails_GetLobbyOwner(void*,Options*){return owner;}
unsigned EOS_LobbyDetails_GetMemberCount(void*,Options*){return unsigned(members.size());}
EOS_ProductUserId EOS_LobbyDetails_GetMemberByIndex(void*,Options* o){return members.at(o->MemberIndex);}
using Callback=void(*)(const Result*);
void EOS_Lobby_SendInvite(int,Options*,void* data,Callback){attempt=data;}
void EOS_Lobby_KickMember(int,Options*,void*,Callback){++kicks;}
#include "../../integrations/quest/native/pair.inc"

int main(){
    for(unsigned i=0;i<names.size();++i) names[i]=std::string(32,char('0'+i));
    me=owner=peers[1]=id(1);
    assert(!offer("bad") && !offer(id(1)));
    assert(offer(id(2)));
    Result failed{attempt,EOS_EResult::Error};
    invited(&failed);
    assert(guests.size()==0 && events.back()=="invite_error");
    assert(offer(id(2)) && offer(id(4)) && offer(id(5)) && !offer(id(3)));
    invited(&failed);
    assert(guests.size()==3);
    members={id(4),id(2),id(1),id(7),id(5)};
    assert(verifyRoster() && kicks==1 && !slot(id(7)) && !guests.size());
    assert(slot(id(4))==3 && slot(id(2))==2);
    assert(offer(id(3)) && offer(id(6)) && !offer(id(7)));
    members={id(6),id(4),id(1),id(2),id(5),id(3)};
    assert(verifyRoster() && !offer("not a user"));
    assert(seated()==6 && !slot(id(7)) && slot(id(4))==4);
    assert(offer(id(7)) && events.back()=="full" && !guests.size());
    auto epoch=world;
    std::reverse(members.begin(),members.end());
    assert(verifyRoster() && world==epoch);
    members.push_back(id(7));
    assert(!verifyRoster());
    members.pop_back();
    resetPair();
    me=id(4); joining=true; target=owner;
    assert(verifyRoster() && world==epoch && slot(me)==4 && !offer(id(7)));
    owner=id(5);
    assert(!verifyRoster());
    owner=id(1);
    members.pop_back();
    assert(verifyRoster() && world!=epoch);
    members.push_back(members.back());
    assert(!verifyRoster() && !errors);
    for(const auto& e:events) for(const auto& name:names) assert(e.find(name)==std::string::npos);
    std::cout<<"PASS roster ordering, offer callbacks, eviction, capacity, host loss (doubles only)\n";
}
