// Included inside the private bridge. No automatic microphone or OS render path.
#ifdef BAGA_RTC
EOS_Lobby_LocalRTCOptions localRTC{};
EOS_Platform_RTCOptions platformRTC{};
EOS_HRTCAudio rtc=nullptr;
EOS_NotificationId rendered=EOS_INVALID_NOTIFICATIONID;
std::string rtcName;
std::mutex audioLock;
std::deque<std::vector<unsigned char>> audioFrames;
std::array<EOS_ProductUserId,stationSeats+1> audible{};
uintptr_t audioSerial=0;
uintptr_t voiceAttempt=0;
enum class VoiceState { Off, Joining, Listening, Cancelling, Leaving, Unavailable };
VoiceState voiceState=VoiceState::Off;
int voicePeer=0;
std::chrono::steady_clock::time_point voiceDeadline{};
void* voiceContext() { return reinterpret_cast<void*>(voiceAttempt); }
void advanceVoice() {
    if (++voiceAttempt==0) ++voiceAttempt;
}
bool microphone=false;

void EOS_CALL renderAudio(const EOS_RTCAudio_AudioBeforeRenderCallbackInfo* r) {
    std::lock_guard<std::mutex> guard(audioLock);
    if (!audioSerial || !r->ParticipantId || !r->RoomName || rtcName!=r->RoomName ||
        reinterpret_cast<uintptr_t>(r->ClientData)!=audioSerial) return;
    unsigned source=1;
    while (source<audible.size() && audible[source]!=r->ParticipantId) ++source;
    if (source==audible.size()) return;
    auto b=r->Buffer;
    if (!b || !b->Frames || b->Channels!=1 || !b->FramesCount || b->FramesCount>2880 ||
        b->SampleRate<8000 || b->SampleRate>48000) return;
    // Bound latency per participant. A busy speaker cannot evict other voices.
    unsigned queued=0;
    for (const auto& packet:audioFrames) queued+=packet[0]==source;
    if (queued>=6) for (auto it=audioFrames.begin();it!=audioFrames.end();++it) {
        if ((*it)[0]==source) { audioFrames.erase(it); break; }
    }
    auto& frame=audioFrames.emplace_back(5+b->FramesCount*2);
    frame[0]=static_cast<unsigned char>(source);
    memcpy(frame.data()+1,&b->SampleRate,4);
    memcpy(frame.data()+5,b->Frames,b->FramesCount*2);
}
// Do the per-sample work on dequeue, outside the RTC callback and lock.
// The Godot Android template uses little-endian pairs of 32-bit floats.
std::vector<unsigned char> playback(const std::vector<unsigned char>& in) {
    if (in.size()<7 || in.size()>5765 || !(in.size()&1)) return {};
    const size_t frames=(in.size()-5)/2;
    std::vector<unsigned char> result(9+8*frames);
    memcpy(result.data(),in.data(),5);
    float peak=0;
    for (size_t i=0;i<frames;++i) {
        int16_t pcm;
        memcpy(&pcm,in.data()+5+2*i,2);
        float v=pcm/32768.f, magnitude=v<0?-v:v;
        if (magnitude>peak) peak=magnitude;
        memcpy(result.data()+9+8*i,&v,4);
        memcpy(result.data()+13+8*i,&v,4);
    }
    memcpy(result.data()+5,&peak,4);
    return result;
}
void stopBuffers() {
    microphone=false;
    {
        std::lock_guard<std::mutex> guard(audioLock);
        audible.fill(nullptr); audioSerial=0; audioFrames.clear(); rtcName.clear();
    }
    if (rtc && rendered) EOS_RTCAudio_RemoveNotifyAudioBeforeRender(rtc,rendered);
    rendered=EOS_INVALID_NOTIFICATIONID; rtc=nullptr;
}
void detachAudio() {
    stopBuffers();
    advanceVoice();
    voicePeer=0;
    voiceState=VoiceState::Off;
}
bool listen(int peer) {
    if (!peers[peer] || peers[peer]==me || lobbyId.empty()) return false;
    auto handle=EOS_Platform_GetRTCInterface(platform);
    if (!handle || !(rtc=EOS_RTC_GetAudioInterface(handle))) return false;
    EOS_Lobby_GetRTCRoomNameOptions o{};
    o.ApiVersion=EOS_LOBBY_GETRTCROOMNAME_API_LATEST;
    o.LocalUserId=me; o.LobbyId=lobbyId.c_str();
    char name[256]={}; uint32_t length=sizeof(name);
    if (EOS_Lobby_GetRTCRoomName(lobby,&o,name,&length)!=EOS_EResult::EOS_Success || !name[0]) return false;
    {
        std::lock_guard<std::mutex> guard(audioLock);
        rtcName=name;
        for (unsigned i=1;i<audible.size();++i) audible[i]=peers[i]==me?nullptr:peers[i];
        audioSerial=voiceAttempt;
    }
    EOS_RTCAudio_AddNotifyAudioBeforeRenderOptions a{};
    a.ApiVersion=EOS_RTCAUDIO_ADDNOTIFYAUDIOBEFORERENDER_API_LATEST;
    a.LocalUserId=me; a.RoomName=name; a.bUnmixedAudio=EOS_TRUE;
    rendered=EOS_RTCAudio_AddNotifyAudioBeforeRender(rtc,&a,voiceContext(),renderAudio);
    if (!rendered) { stopBuffers(); return false; }
    return true;
}
// Manual room membership is separate from permission and from PTT.
// Never allow a late success to arm a microphone or attach to a new pair.
bool sameRoom(void* data,const char* id) {
    return data==voiceContext() && id && !lobbyId.empty() && lobbyId==id;
}
void EOS_CALL voiceLeft(const EOS_Lobby_LeaveRTCRoomCallbackInfo* r) {
    if (!sameRoom(r->ClientData,r->LobbyId) || voiceState!=VoiceState::Leaving) return;
    voiceState=r->ResultCode==EOS_EResult::EOS_Success ? VoiceState::Off : VoiceState::Unavailable;
    if (voiceState==VoiceState::Unavailable) emit("voice_error");
}
void leaveVoice() {
    stopBuffers();
    if (voiceState==VoiceState::Joining) { voiceState=VoiceState::Cancelling; return; }
    if (voiceState!=VoiceState::Listening) return;
    voiceState=VoiceState::Leaving;
    voiceDeadline=std::chrono::steady_clock::now()+std::chrono::seconds(10);
    EOS_Lobby_LeaveRTCRoomOptions o{};
    o.ApiVersion=EOS_LOBBY_LEAVERTCROOM_API_LATEST;
    o.LocalUserId=me; o.LobbyId=lobbyId.c_str();
    EOS_Lobby_LeaveRTCRoom(lobby,&o,voiceContext(),voiceLeft);
}
void EOS_CALL voiceJoined(const EOS_Lobby_JoinRTCRoomCallbackInfo* r) {
    if (!sameRoom(r->ClientData,r->LobbyId) ||
        (voiceState!=VoiceState::Joining && voiceState!=VoiceState::Cancelling)) return;
    const bool cancelled=voiceState==VoiceState::Cancelling;
    if (r->ResultCode!=EOS_EResult::EOS_Success) {
        voiceState=VoiceState::Off;
        if (!cancelled) emit("voice_error");
        return;
    }
    voiceState=VoiceState::Listening;
    if (cancelled || std::chrono::steady_clock::now()>=voiceDeadline || !listen(voicePeer)) {
        leaveVoice();
        if (!cancelled) emit("voice_error");
    } else emit("voice_ready");
}
bool joinVoice(int peer) {
    if (voiceState!=VoiceState::Off || peer<1 || peer>=int(peers.size()) ||
        !peers[peer] || peers[peer]==me || lobbyId.empty()) return false;
    advanceVoice();
    voicePeer=peer;
    voiceState=VoiceState::Joining;
    voiceDeadline=std::chrono::steady_clock::now()+std::chrono::seconds(10);
    EOS_Lobby_JoinRTCRoomOptions o{};
    o.ApiVersion=EOS_LOBBY_JOINRTCROOM_API_LATEST;
    o.LocalUserId=me; o.LobbyId=lobbyId.c_str(); o.LocalRTCOptions=&localRTC;
    EOS_Lobby_JoinRTCRoom(lobby,&o,voiceContext(),voiceJoined);
    return true;
}
void pollVoice() {
    if (std::chrono::steady_clock::now()<voiceDeadline) return;
    if (voiceState==VoiceState::Joining) {
        leaveVoice();
        emit("voice_error");
    } else if (voiceState==VoiceState::Leaving) {
        voiceState=VoiceState::Unavailable;
        emit("voice_error");
    }
}
bool sendAudio(JNIEnv* env,jbyteArray data) {
    if (!microphone || !rtc || !rendered || env->GetArrayLength(data)!=960) return false;
    std::array<int16_t,480> samples{};
    env->GetByteArrayRegion(data,0,960,reinterpret_cast<jbyte*>(samples.data()));
    EOS_RTCAudio_AudioBuffer b{};
    b.ApiVersion=EOS_RTCAUDIO_AUDIOBUFFER_API_LATEST;
    b.Frames=samples.data(); b.FramesCount=480; b.Channels=1; b.SampleRate=48000;
    EOS_RTCAudio_SendAudioOptions o{};
    o.ApiVersion=EOS_RTCAUDIO_SENDAUDIO_API_LATEST;
    o.LocalUserId=me; o.RoomName=rtcName.c_str(); o.Buffer=&b;
    return EOS_RTCAudio_SendAudio(rtc,&o)==EOS_EResult::EOS_Success;
}
#else
void detachAudio() {}
#endif
