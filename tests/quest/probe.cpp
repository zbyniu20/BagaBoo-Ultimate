#include "../../integrations/quest/diagnostic/probe.hpp"
#include <cassert>
#include <iostream>
int main() {
    Probe p;
    p.begin(0,0); assert(p.read(0)=="denied");
    p.begin(1,0); assert(!p.check(2,true,1) && p.read(1)=="pending");
    assert(!p.check(1,false,2) && p.read(2)=="denied");
    p.begin(3,10); assert(p.check(3,true,20)); p.request=4;
    p.account(4,0,50); assert(p.read(50)=="denied");
    p.begin(5,100); assert(p.check(5,true,104)); p.request=6;
    p.account(6,UINT64_MAX,105); assert(p.read(106)=="18446744073709551615");
    p.step=Probe::Recheck; p.request=7; p.account(7,42,3000);
    assert(p.read(3000)=="changed" && !p.handle);
    p.begin(8,4000); assert(p.check(8,true,4001)); p.request=9;
    p.account(9,9007199254740993ULL,4002);
    assert(p.read(4003)=="9007199254740993" && p.read(24002)=="off");
    p.begin(10,25000); p.clear(); assert(!p.check(10,true,25009));
    p.begin(11,26000); assert(!p.check(11,true,36000));
    std::cout<<"PASS probe state and precision\n";
}
