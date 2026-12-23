#pragma once
#include <array>
#include <cstdint>
#include <chrono>

// Authorisation lives only for the current host and lobby. A stale completion
// cannot grant membership. Pending offers expire independently of active seats.
template<class Id> struct GuestList {
    using Clock=std::chrono::steady_clock;
    using Time=Clock::time_point;
    struct Offer { Id id{}; Time until{}; uintptr_t attempt{}; };
    std::array<Offer,3> offers{};
    void expire(Time now) {
        for(auto& o:offers) if(o.id && now>=o.until) o={};
    }
    int size() const { int n=0; for(auto& o:offers) n+=o.id!=Id{}; return n; }
    bool contains(Id id) const {
        for(auto& o:offers) if(id && o.id==id) return true;
        return false;
    }
    bool add(Id id,int seated,Time now,uintptr_t attempt) {
        expire(now);
        if(!id || contains(id) || seated+size()>=6) return false;
        for(auto& o:offers) if(!o.id) {
            o={id,now+std::chrono::seconds(10),attempt};
            return true;
        }
        return false;
    }
    bool cancel(uintptr_t attempt) {
        for(auto& o:offers) if(o.id && o.attempt==attempt) {o={}; return true;}
        return false;
    }
    void admit(Id id) { for(auto& o:offers) if(o.id==id) o={}; }
};
