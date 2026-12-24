// Deterministic API doubles for transfer logic. This is not a vendor ABI test.
#include <algorithm>
#include <cassert>
#include <cstdint>
#include <cstring>
#include <iostream>
#include <string>
#include <vector>
#define EOS_CALL
constexpr int EOS_PLAYERDATASTORAGE_READFILE_API_LATEST=1;
constexpr int EOS_PLAYERDATASTORAGE_WRITEFILE_API_LATEST=1;
constexpr bool EOS_TRUE=true;
using EOS_HPlayerDataStorageFileTransferRequest=void*;
enum class EOS_EResult { EOS_Success, EOS_NotFound, Failure };
enum class EOS_PlayerDataStorage_EReadResult { EOS_RR_ContinueReading, EOS_RR_FailRequest };
enum class EOS_PlayerDataStorage_EWriteResult { EOS_WR_CompleteRequest, EOS_WR_ContinueWriting, EOS_WR_FailRequest };
struct EOS_PlayerDataStorage_ReadFileDataCallbackInfo {
    void *ClientData;
    int LocalUserId;
    const void *DataChunk;
    uint32_t DataChunkLengthBytes,TotalFileSizeBytes;
    bool bIsLastChunk;
};
struct EOS_PlayerDataStorage_WriteFileDataCallbackInfo {
    void *ClientData;
    int LocalUserId;
    uint32_t DataBufferLengthBytes;
};
struct EOS_PlayerDataStorage_ReadFileCallbackInfo {
    void *ClientData;
    int LocalUserId;
    EOS_EResult ResultCode;
};
using EOS_PlayerDataStorage_WriteFileCallbackInfo=EOS_PlayerDataStorage_ReadFileCallbackInfo;
struct EOS_PlayerDataStorage_ReadFileOptions {
    int ApiVersion,LocalUserId;
    const char *Filename;
    uint32_t ReadChunkLengthBytes;
    EOS_PlayerDataStorage_EReadResult (*ReadFileDataCallback)(const EOS_PlayerDataStorage_ReadFileDataCallbackInfo*);
};
struct EOS_PlayerDataStorage_WriteFileOptions {
    int ApiVersion,LocalUserId;
    const char *Filename;
    uint32_t ChunkLengthBytes;
    EOS_PlayerDataStorage_EWriteResult (*WriteFileDataCallback)(const EOS_PlayerDataStorage_WriteFileDataCallbackInfo*,void*,uint32_t*);
};
int platform=1,me=4,cancelled=0,released=0;
enum { OFF, READY } step=READY;
bool storageOnly=true;
std::string event;
void emit(const char* msg) { event=msg; }
void* context() { return &platform; }
bool current(void* ctx) { return ctx==context(); }
void EOS_PlayerDataStorageFileTransferRequest_CancelRequest(void*) { ++cancelled; }
void EOS_PlayerDataStorageFileTransferRequest_Release(void*) { ++released; }
int EOS_Platform_GetPlayerDataStorageInterface(int p) { return p; }
using Done=void(*)(const EOS_PlayerDataStorage_ReadFileCallbackInfo*);
void* EOS_PlayerDataStorage_ReadFile(int,const EOS_PlayerDataStorage_ReadFileOptions *o,void *ctx,Done) {
    assert(o->ReadChunkLengthBytes==65536 && o->LocalUserId==me && o->ReadFileDataCallback);
    return ctx;
}
void* EOS_PlayerDataStorage_WriteFile(int,const EOS_PlayerDataStorage_WriteFileOptions *o,void *ctx,Done) {
    assert(o->ChunkLengthBytes==65536 && o->LocalUserId==me && o->WriteFileDataCallback);
    return ctx;
}
#include "../../integrations/quest/native/storage.inc"

int main() {
    step=OFF;
    assert(!begin30({}));
    step=READY;
    storageOnly=false;
    assert(!begin30({1}));
    storageOnly=true;
    assert(!begin30(std::vector<uint8_t>(cap30+1)));
    assert(begin30({}) && !begin30({1}));
    EOS_PlayerDataStorage_ReadFileCallbackInfo result{context(),me,EOS_EResult::EOS_NotFound};
    readDone30(&result);
    assert(event=="empty30" && begin30({}));
    result.ResultCode=EOS_EResult::Failure;
    readDone30(&result);
    assert(event=="error30" && begin30({}));
    EOS_PlayerDataStorage_ReadFileDataCallbackInfo r{nullptr,me,"abc",3,6,false};
    assert(chunk30(&r)==Read30::EOS_RR_FailRequest);
    r.ClientData=context();
    r.TotalFileSizeBytes=cap30+1;
    assert(chunk30(&r)==Read30::EOS_RR_FailRequest);
    r.TotalFileSizeBytes=6;
    assert(chunk30(&r)==Read30::EOS_RR_ContinueReading);
    r.bIsLastChunk=true;
    assert(chunk30(&r)==Read30::EOS_RR_ContinueReading);
    assert(chunk30(&r)==Read30::EOS_RR_FailRequest);
    result.ResultCode=EOS_EResult::EOS_Success;
    readDone30(&result);
    assert(event=="read30" && std::string(bytes30.begin(),bytes30.end())=="abcabc");
    release30();
    assert(released==3 && !cancelled && bytes30.empty());
    assert(begin30({1,2,3,4,5}));
    uint8_t out[6]={};
    uint32_t n=20;
    EOS_PlayerDataStorage_WriteFileDataCallbackInfo w{context(),me+1,3};
    assert(send30(&w,out,&n)==Write30::EOS_WR_FailRequest && n==0);
    w.LocalUserId=me;
    assert(send30(&w,out,&n)==Write30::EOS_WR_ContinueWriting && n==3);
    assert(send30(&w,out+3,&n)==Write30::EOS_WR_CompleteRequest && n==2);
    for (int i=0;i<5;++i) assert(out[i]==i+1);
    assert(out[5]==0);
    writeDone30(&result);
    assert(event=="wrote30" && begin30({}));
    release30();
    result.ClientData=nullptr;
    readDone30(&result);
    assert(cancelled==1 && released==5 && event=="wrote30");
    std::cout<<"Storage30 OK\n";
}
