#include "../../integrations/quest/native/guest_list.hpp"
#include <cassert>
#include <iostream>
int main() {
    using namespace std::chrono;
    GuestList<int> list;
    auto t=steady_clock::now();
    for (int n=0;n<20;++n) {
        auto seq=100*n+1;
        assert(list.add(2,1,t,seq));
        assert(!list.add(2,1,t,seq+1));
        assert(list.add(3,1,t,seq+2));
        assert(list.add(4,1,t,seq+3));
        assert(!list.add(5,1,t,seq+4));
        assert(list.cancel(seq+3) && list.add(5,1,t,seq+5));
        list.expire(t+milliseconds(9999));
        assert(list.size()==3);
        t+=seconds(10);
        list.expire(t);
        assert(!list.contains(2) && list.add(2,1,t,seq+6));
        assert(!list.cancel(seq) && list.contains(2));
        list.admit(2);
        assert(list.add(3,2,t,seq+7) && list.add(4,2,t,seq+8) && list.add(5,2,t,seq+9));
        for (int i=3;i<=5;++i) list.admit(i);
        assert(list.add(6,5,t,seq+10));
        assert(!list.add(7,5,t,seq+11));
        list.admit(6);
        assert(!list.add(7,6,t,seq+12) && !list.contains(7));
    }
    for(int latency:{0,50,150,300,800}) {
        for(int reaction:{0,8000,9600,9800,9999}) {
            GuestList<int> path;
            assert(path.add(2,1,t,1));
            path.expire(t+milliseconds(2*latency+reaction));
            assert(path.arriving(2));
            if(2*latency+reaction>=10000) assert(!path.contains(2));
            path.expire(t+milliseconds(12000));
            assert(!path.arriving(2));
        }
    }
    GuestList<int> pending;
    assert(pending.add(2,1,t,1));
    pending.expire(t+milliseconds(10100));
    assert(pending.cancel(1) && !pending.arriving(2));
    std::cout << "PASS 20 cycles offer/expiry/retry/cancel/overflow\n";
}
