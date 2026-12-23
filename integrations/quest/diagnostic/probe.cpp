// Meta-only USB build. No EOS headers, credentials, login, RTC or proof.
#include <jni.h>
#include <OVR_Platform.h>
#include <chrono>
#include "probe.hpp"
namespace {
Probe p;
bool ready=false;
int ticket=-1;
uint64_t clockMs() {
    return std::chrono::duration_cast<std::chrono::milliseconds>(
        std::chrono::steady_clock::now().time_since_epoch()).count();
}
void readAccount() {
    p.request=ovr_User_GetLoggedInUser();
    if (!p.request) p.clear(Probe::Denied);
}
}
#define PROBE(name) Java_game_bagaboo_quest_BagaProbe_##name
extern "C" JNIEXPORT jboolean JNICALL PROBE(start)(JNIEnv* env,jobject,jobject ctx,jint generation,jstring app) {
    if (generation<1 || !app) return false;
    p.clear(); ticket=generation;
    if (!ready) {
        const char* text=env->GetStringUTFChars(app,nullptr);
        if (!text) return false;
        ready=ovr_PlatformInitializeAndroid(text,ctx,env)==ovrPlatformInitialize_Success;
        env->ReleaseStringUTFChars(app,text);
    }
    if (!ready) return false;
    p.begin(ovr_Entitlement_GetIsViewerEntitled(),clockMs());
    return p.request!=0;
}
extern "C" JNIEXPORT jstring JNICALL PROBE(next)(JNIEnv* env,jobject,jint generation) {
    if (generation!=ticket || ticket<1) return env->NewStringUTF("off");
    const auto now=clockMs();
    p.tick(now);
    if (p.step==Probe::Visible && now>=p.refresh) {
        p.step=Probe::Recheck;
        readAccount();
    }
    if (p.step==Probe::Recheck && now>=p.refresh+2500) p.clear(Probe::Denied);
    for (int i=0;i<24 && p.request;i++) {
        auto msg=ovr_PopMessage();
        if (!msg) break;
        auto req=ovr_Message_GetRequestID(msg);
        if (req==p.request) {
            bool ok=!ovr_Message_IsError(msg);
            if (p.step==Probe::Entitlement) {
                if (p.check(req,ok,now)) readAccount();
            } else {
                auto account=ok?ovr_Message_GetUser(msg):nullptr;
                p.account(req,account?ovr_User_GetID(account):0,now);
            }
        }
        ovr_FreeMessage(msg);
    }
    return env->NewStringUTF(p.read(now).c_str());
}
extern "C" JNIEXPORT void JNICALL PROBE(clear)(JNIEnv*,jobject) {
    ticket=-1; p.clear();
}
