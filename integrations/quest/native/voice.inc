// Included inside the private bridge. No automatic microphone or OS render path.
#ifdef BAGA_RTC
EOS_Lobby_LocalRTCOptions localRTC{};
EOS_Platform_RTCOptions platformRTC{};
EOS_HRTCAudio rtc=nullptr;
EOS_NotificationId rendered=EOS_INVALID_NOTIFICATIONID;
std::string rtcName;
std::mutex audioLock;
std::deque<std::vector<unsigned char>> audioFrames;
EOS_ProductUserId audible=nullptr;
int audioSerial=-1;
bool microphone=false;

void EOS_CALL renderAudio(const EOS_RTCAudio_AudioBeforeRenderCallbackInfo* r) {
    std::lock_guard<std::mutex> guard(audioLock);
    if (!audible || r->ParticipantId!=audible || !r->RoomName || rtcName!=r->RoomName ||
        reinterpret_cast<intptr_t>(r->ClientData)!=audioSerial) return;
    auto b=r->Buffer;
    if (!b || !b->Frames || b->Channels!=1 || !b->FramesCount || b->FramesCount>2880 ||
        b->SampleRate<8000 || b->SampleRate>48000) return;
    if (audioFrames.size()>=6) audioFrames.pop_front();
    auto& frame=audioFrames.emplace_back(4+b->FramesCount*2);
    memcpy(frame.data(),&b->SampleRate,4);
    memcpy(frame.data()+4,b->Frames,b->FramesCount*2);
}
void detachAudio() {
    microphone=false;
    {
        std::lock_guard<std::mutex> guard(audioLock);
        audible=nullptr; audioSerial=-1; audioFrames.clear(); rtcName.clear();
    }
    if (rtc && rendered) EOS_RTCAudio_RemoveNotifyAudioBeforeRender(rtc,rendered);
    rendered=EOS_INVALID_NOTIFICATIONID; rtc=nullptr;
}
bool listen(int peer) {
    detachAudio();
    if (!peers[peer] || peers[peer]==me || lobbyId.empty()) return false;
    auto handle=EOS_Platform_GetRTCInterface(platform);
    if (!handle || !(rtc=EOS_RTC_GetAudioInterface(handle))) return false;
    EOS_Lobby_GetRTCRoomNameOptions o{};
    o.ApiVersion=EOS_LOBBY_GETRTCROOMNAME_API_LATEST;
    o.LocalUserId=me; o.LobbyId=lobbyId.c_str();
    char name[256]={}; uint32_t length=sizeof(name);
    if (EOS_Lobby_GetRTCRoomName(lobby,&o,name,&length)!=EOS_Success || !name[0]) return false;
    {
        std::lock_guard<std::mutex> guard(audioLock);
        rtcName=name; audible=peers[peer]; audioSerial=serial;
    }
    EOS_RTCAudio_AddNotifyAudioBeforeRenderOptions a{};
    a.ApiVersion=EOS_RTCAUDIO_ADDNOTIFYAUDIOBEFORERENDER_API_LATEST;
    a.LocalUserId=me; a.RoomName=name; a.bUnmixedAudio=EOS_TRUE;
    rendered=EOS_RTCAudio_AddNotifyAudioBeforeRender(rtc,&a,context(),renderAudio);
    if (!rendered) { detachAudio(); return false; }
    return true;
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
    return EOS_RTCAudio_SendAudio(rtc,&o)==EOS_Success;
}
#else
void detachAudio() {}
#endif
