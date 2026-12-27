// Unit test doubles for the state transitions in voice.inc. No vendor ABI or network.
#include <array>
#include "../../integrations/quest/native/guest_list.hpp"
#include <cassert>
#include <chrono>
#include <cstdint>
#include <cstring>
#include <deque>
#include <iostream>
#include <mutex>
#include <string>
#include <vector>

#define EOS_CALL
#define BAGA_RTC
using EOS_ProductUserId = const int*;
using EOS_HRTCAudio = const int*;
using EOS_NotificationId = uintptr_t;
enum EOS_EResult { EOS_Success=0 };
constexpr int EOS_TRUE=1, EOS_INVALID_NOTIFICATIONID=0;
constexpr int EOS_LOBBY_GETRTCROOMNAME_API_LATEST=1, EOS_RTCAUDIO_ADDNOTIFYAUDIOBEFORERENDER_API_LATEST=1;
constexpr int EOS_LOBBY_JOINRTCROOM_API_LATEST=1, EOS_LOBBY_LEAVERTCROOM_API_LATEST=1;
constexpr int EOS_RTCAUDIO_AUDIOBUFFER_API_LATEST=1, EOS_RTCAUDIO_SENDAUDIO_API_LATEST=1;
struct EOS_Lobby_LocalRTCOptions {};
struct EOS_Platform_RTCOptions {};
struct EOS_RTCAudio_AudioBuffer {
    int ApiVersion;
    int16_t* Frames;
    uint32_t FramesCount,Channels,SampleRate;
};
struct EOS_RTCAudio_AudioBeforeRenderCallbackInfo {
    void* ClientData;
    EOS_ProductUserId ParticipantId;
    const char* RoomName;
    EOS_RTCAudio_AudioBuffer* Buffer;
};
struct Options {
    int ApiVersion;
    EOS_ProductUserId LocalUserId;
    const char *LobbyId, *RoomName;
    bool bUnmixedAudio;
    EOS_Lobby_LocalRTCOptions* LocalRTCOptions;
    EOS_RTCAudio_AudioBuffer* Buffer;
};
struct Result { int ResultCode; void* ClientData; const char* LobbyId; };
using EOS_Lobby_GetRTCRoomNameOptions=Options;
using EOS_Lobby_JoinRTCRoomOptions=Options;
using EOS_Lobby_LeaveRTCRoomOptions=Options;
using EOS_RTCAudio_AddNotifyAudioBeforeRenderOptions=Options;
using EOS_RTCAudio_SendAudioOptions=Options;
using EOS_Lobby_JoinRTCRoomCallbackInfo=Result;
using EOS_Lobby_LeaveRTCRoomCallbackInfo=Result;
using jbyte=char;
using jbyteArray=std::vector<char>*;
struct JNIEnv {
    int GetArrayLength(jbyteArray a) { return int(a->size()); }
    void GetByteArrayRegion(jbyteArray a,int start,int n,char* out) { memcpy(out,a->data()+start,n); }
};
int platform=1,lobby=2,player=3,other=4,unknown=5,subscriptions=0,sent=0;
EOS_ProductUserId me=&player;
std::array<EOS_ProductUserId,31> peers{nullptr,me,&other};
std::string lobbyId="test",lastEvent;
void emit(const char* event) { lastEvent=event; }
int EOS_Platform_GetRTCInterface(int) { return 1; }
EOS_HRTCAudio EOS_RTC_GetAudioInterface(int) { return &platform; }
int EOS_Lobby_GetRTCRoomName(int,Options*,char* out,uint32_t*) { strcpy(out,"room"); return 0; }
int EOS_RTCAudio_AddNotifyAudioBeforeRender(EOS_HRTCAudio,Options* opt,void*,void(*)(const EOS_RTCAudio_AudioBeforeRenderCallbackInfo*)) {
    assert(opt->bUnmixedAudio);
    return ++subscriptions;
}
void EOS_RTCAudio_RemoveNotifyAudioBeforeRender(EOS_HRTCAudio,uintptr_t) { --subscriptions; }
void EOS_Lobby_JoinRTCRoom(int,Options* opt,void*,void(*)(const Result*)) { assert(opt->LocalRTCOptions); }
void EOS_Lobby_LeaveRTCRoom(int,Options*,void*,void(*)(const Result*)) {}
int EOS_RTCAudio_SendAudio(EOS_HRTCAudio,Options* opt) {
    assert(opt->Buffer->FramesCount==480 && opt->Buffer->SampleRate==48000);
    ++sent;
    return 0;
}
#include "../../integrations/quest/native/voice.inc"

int main() {
    assert(!joinVoice(1) && !joinVoice(30) && joinVoice(2) && !joinVoice(2));
    Result stale{0,voiceContext(),"test"};
    leaveVoice();
    voiceJoined(&stale);
    assert(voiceState==VoiceState::Leaving && !subscriptions);
    voiceLeft(&stale);
    int guests[4]{};
    for(int i=0;i<4;i++) peers[i+3]=&guests[i];
    assert(joinVoice(2));
    voiceJoined(&stale);
    assert(!subscriptions && voiceState==VoiceState::Joining);
    Result ok{0,voiceContext(),"test"};
    voiceJoined(&ok);
    assert(lastEvent=="voice_ready" && subscriptions==1 && !microphone);
    std::array<int16_t,480> samples{};
    EOS_RTCAudio_AudioBuffer buf{1,samples.data(),480,1,48000};
    EOS_RTCAudio_AudioBeforeRenderCallbackInfo incoming{voiceContext(),&unknown,"room",&buf};
    renderAudio(&incoming);
    incoming.ParticipantId=&other;
    incoming.RoomName="different";
    renderAudio(&incoming);
    incoming.RoomName="room";
    incoming.ClientData=stale.ClientData;
    renderAudio(&incoming);
    incoming.ClientData=ok.ClientData;
    buf.Channels=2;
    renderAudio(&incoming);
    assert(audioFrames.empty());
    buf.Channels=1;
    samples[0]=-32768; samples[1]=16384;
    for (int i=0;i<20;++i) renderAudio(&incoming);
    assert(audioFrames.size()==6 && audioFrames.front().size()==965 && audioFrames.front()[0]==2);
    auto stereo=playback(audioFrames.front());
    assert(stereo.size()==3849 && stereo[0]==2 && playback({}).empty());
    float result[5]{};
    memcpy(result,stereo.data()+5,sizeof(result));
    assert(result[0]==1 && result[1]==-1 && result[2]==-1 && result[3]==.5f && result[4]==.5f);
    for (int id=3;id<=6;id++) {
        incoming.ParticipantId=peers[id];
        for (int n=0;n<10;n++) renderAudio(&incoming);
    }
    assert(audioFrames.size()==30);
    for (unsigned i=0;i<30;i++) assert(audioFrames[i][0]==2+i/6);
    incoming.ParticipantId=me;
    renderAudio(&incoming);
    assert(audioFrames.size()==30 && audioFrames.back()[0]==6);
    JNIEnv env;
    std::vector<char> pcm(960);
    assert(!sendAudio(&env,&pcm));
    microphone=true;
    assert(sendAudio(&env,&pcm) && sent==1);
    leaveVoice();
    renderAudio(&incoming);
    assert(!microphone && !subscriptions && audioFrames.empty() && !sendAudio(&env,&pcm));
    voiceLeft(&ok);
    assert(joinVoice(2));
    voiceDeadline={};
    pollVoice();
    assert(lastEvent=="voice_error" && voiceState==VoiceState::Cancelling);
    Result late{0,voiceContext(),"test"};
    detachAudio();
    voiceJoined(&late);
    assert(!subscriptions && voiceState==VoiceState::Off);
    std::cout << "PASS voice lifecycle (local doubles only)\n";
}
