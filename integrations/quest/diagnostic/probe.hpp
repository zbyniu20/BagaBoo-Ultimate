#pragma once
#include <string>
#include <cstdint>
// No parsing through float, JVM Long, JSON numbers or script integers.
class Probe {
public:
    enum Step { Off, Entitlement, Account, Visible, Recheck, Denied, Changed };
    Step step=Off;
    uint64_t request=0;
    uint64_t handle=0;
    uint64_t expires=0, refresh=0;

    void clear(Step state=Off) {
        handle=request=refresh=expires=0;
        step=state;
    }
    void begin(uint64_t req,uint64_t now) {
        clear(req?Entitlement:Denied);
        if (req) { request=req; expires=now+10000; }
    }
    void tick(uint64_t now) {
        if (expires && now>=expires) clear(handle?Off:Denied);
    }
    bool check(uint64_t req,bool ok,uint64_t now) {
        tick(now);
        if (!req || req!=request || step!=Entitlement) return false;
        if (!ok) { clear(Denied); return false; }
        step=Account; request=0;
        return true;
    }
    void account(uint64_t req,uint64_t id,uint64_t now) {
        tick(now);
        if (!req || req!=request || (step!=Account && step!=Recheck)) return;
        if (!id) { clear(Denied); return; }
        if (handle && handle!=id) { clear(Changed); return; }
        if (!handle) expires=now+20000;
        step=Visible;
        handle=id; request=0; refresh=now+2000;
    }
    std::string read(uint64_t now) {
        tick(now);
        if ((step==Visible || step==Recheck) && handle) return std::to_string(handle);
        if (step==Denied) return "denied";
        if (step==Changed) return "changed";
        return step==Off?"off":"pending";
    }
};
