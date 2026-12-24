// Included inside bridge.cpp. Exactly one transfer per dedicated Connect session.
// Callbacks run during EOS_Platform_Tick with the plugin monitor held.
constexpr size_t cap30=8u*1024u*1024u;
constexpr char file30[]="station30.json";
EOS_HPlayerDataStorageFileTransferRequest transfer30=nullptr;
enum class IO30 { idle, reading, writing, ready };
IO30 io30=IO30::idle;
std::vector<uint8_t> bytes30;
size_t offset30=0;
bool last30=false;

void release30() {
    if (transfer30) {
        if (io30==IO30::reading || io30==IO30::writing)
            EOS_PlayerDataStorageFileTransferRequest_CancelRequest(transfer30);
        EOS_PlayerDataStorageFileTransferRequest_Release(transfer30);
    }
    transfer30=nullptr;
    io30=IO30::idle;
    std::fill(bytes30.begin(),bytes30.end(),0);
    bytes30.clear(); offset30=0; last30=false;
}
using Read30=EOS_PlayerDataStorage_EReadResult;
using Write30=EOS_PlayerDataStorage_EWriteResult;
Read30 EOS_CALL chunk30(const EOS_PlayerDataStorage_ReadFileDataCallbackInfo *r) {
    if (!current(r->ClientData) || io30!=IO30::reading || r->LocalUserId!=me ||
        last30 || !r->DataChunk || !r->DataChunkLengthBytes ||
        r->TotalFileSizeBytes>cap30 || bytes30.size()+r->DataChunkLengthBytes>r->TotalFileSizeBytes)
        return Read30::EOS_RR_FailRequest;
    auto p=static_cast<const uint8_t*>(r->DataChunk);
    bytes30.insert(bytes30.end(),p,p+r->DataChunkLengthBytes);
    last30=r->bIsLastChunk==EOS_TRUE;
    if (last30 && bytes30.size()!=r->TotalFileSizeBytes) return Read30::EOS_RR_FailRequest;
    return Read30::EOS_RR_ContinueReading;
}
Write30 EOS_CALL send30(const EOS_PlayerDataStorage_WriteFileDataCallbackInfo *r,void *out,uint32_t *written) {
    *written=0;
    if (!current(r->ClientData) || io30!=IO30::writing || r->LocalUserId!=me ||
        !out || !r->DataBufferLengthBytes || offset30>=bytes30.size()) return Write30::EOS_WR_FailRequest;
    *written=static_cast<uint32_t>(std::min<size_t>(r->DataBufferLengthBytes,bytes30.size()-offset30));
    std::memcpy(out,bytes30.data()+offset30,*written);
    offset30+=*written;
    return offset30==bytes30.size()?Write30::EOS_WR_CompleteRequest:Write30::EOS_WR_ContinueWriting;
}
void EOS_CALL readDone30(const EOS_PlayerDataStorage_ReadFileCallbackInfo *r) {
    if (!current(r->ClientData) || io30!=IO30::reading || r->LocalUserId!=me) return;
    if (r->ResultCode==EOS_EResult::EOS_Success && last30 && !bytes30.empty()) {
        io30=IO30::ready; emit("read30");
    } else {
        io30=IO30::idle;
        emit(r->ResultCode==EOS_EResult::EOS_NotFound && bytes30.empty()?"empty30":"error30");
    }
}
void EOS_CALL writeDone30(const EOS_PlayerDataStorage_WriteFileCallbackInfo *r) {
    if (!current(r->ClientData) || io30!=IO30::writing || r->LocalUserId!=me) return;
    io30=IO30::idle;
    emit(r->ResultCode==EOS_EResult::EOS_Success && offset30==bytes30.size()?"wrote30":"error30");
}
bool begin30(std::vector<uint8_t> data) {
    if (io30!=IO30::idle || !storageOnly || !platform || !me || step!=READY || data.size()>cap30) return false;
    auto storage=EOS_Platform_GetPlayerDataStorageInterface(platform);
    if (!storage) return false;
    release30();
    if (data.empty()) {
        EOS_PlayerDataStorage_ReadFileOptions o{};
        o.ApiVersion=EOS_PLAYERDATASTORAGE_READFILE_API_LATEST;
        o.LocalUserId=me; o.Filename=file30;
        o.ReadChunkLengthBytes=65536; o.ReadFileDataCallback=chunk30;
        io30=IO30::reading;
        transfer30=EOS_PlayerDataStorage_ReadFile(storage,&o,context(),readDone30);
    } else {
        bytes30.swap(data);
        EOS_PlayerDataStorage_WriteFileOptions o{};
        o.ApiVersion=EOS_PLAYERDATASTORAGE_WRITEFILE_API_LATEST;
        o.LocalUserId=me; o.Filename=file30;
        o.ChunkLengthBytes=65536; o.WriteFileDataCallback=send30;
        io30=IO30::writing;
        transfer30=EOS_PlayerDataStorage_WriteFile(storage,&o,context(),writeDone30);
    }
    return transfer30!=nullptr;
}
