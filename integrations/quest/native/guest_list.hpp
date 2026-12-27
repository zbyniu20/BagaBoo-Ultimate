#pragma once
#include <array>
// Standard beta and expanded station are different EOS buckets.
#ifdef BAGA_STATION30
constexpr int stationSeats=30;
constexpr const char* stationBucket="BagaQuest52Radio";
#else
constexpr int stationSeats=6;
constexpr const char* stationBucket="BagaQuest26Yard";
#endif
#include <cstdint>
#include <chrono>

// Authorisation lives only for the current host and lobby. A stale completion
// cannot grant membership. Pending offers expire independently of active seats.
template<class Id> struct GuestList {
    using Clock=std::chrono::steady_clock;
    using Time=Clock::time_point;
    struct Offer { Id id{}; Time until{}; uintptr_t attempt{}; };
    std::array<Offer,3> offers{};
    // The guest answers within 10 seconds of receipt. Membership may arrive
    // slightly later on the owner. Never keep these as active invitations.
    std::array<Offer,3> transit{};
    void expire(Time now) {
        for(auto& o:transit) if(o.id && now>=o.until) o={};
        for(auto& o:offers) if(o.id && now>=o.until) {
            o.until+=std::chrono::seconds(2);
            if(now<o.until) for(auto& waiting:transit) if(!waiting.id) { waiting=o; break; }
            o={};
        }
    }
    int size() const { int n=0; for(auto& o:offers) n+=o.id!=Id{}; return n; }
    bool contains(Id id) const {
        for(auto& o:offers) if(id && o.id==id) return true;
        return false;
    }
    bool arriving(Id id) const {
        for(const auto& o:transit) if(id && o.id==id) return true;
        return contains(id);
    }
    bool add(Id id,int seated,Time now,uintptr_t attempt) {
        expire(now);
        if(!id || contains(id) || seated+size()>=stationSeats) return false;
        admit(id);
        for(auto& o:offers) if(!o.id) {
            o={id,now+std::chrono::seconds(10),attempt};
            return true;
        }
        return false;
    }
    bool cancel(uintptr_t attempt) {
        for(auto& o:offers) if(o.id && o.attempt==attempt) {o={}; return true;}
        for(auto& o:transit) if(o.id && o.attempt==attempt) {o={}; return true;}
        return false;
    }
    void admit(Id id) {
        for(auto& o:offers) if(o.id==id) o={};
        for(auto& o:transit) if(o.id==id) o={};
    }
};
