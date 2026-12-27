extends RefCounted
# Web account service public key. Verify ES256 using the engine's Crypto API.
const PUBLIC_KEY="-----BEGIN PUBLIC KEY-----\nMFkwEwYHKoZIzj0CAQYIKoZIzj0DAQcDQgAEAGYlRJ1xTyj3QBHSlF9+P3uVBTBE\nAWKO/l6xAR0wxCGtCVdUryDs1wiHFMw9awwyvejzd5+D/gf5WRPevD5SVQ==\n-----END PUBLIC KEY-----\n"
static func decode(value):
	if value.is_empty() or value.length()%4==1: return PackedByteArray()
	for ch in value:
		if ch not in "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789_-": return PackedByteArray()
	return Marshalls.base64_to_raw(value.replace("-","+").replace("_","/")+"=".repeat(posmod(-value.length(),4)))
static func der_signature(raw):
	# Convert JOSE's fixed-width pair to ASN.1 INTEGER fields for Crypto.verify.
	var seq=PackedByteArray()
	for start in [0,32]:
		var data=raw.slice(start,start+32)
		while data.size()>1 and data[0]==0: data=data.slice(1)
		if data[0]>=128: data.insert(0,0)
		seq.append_array(PackedByteArray([2,data.size()]))
		seq.append_array(data)
	var out=PackedByteArray([48,seq.size()])
	out.append_array(seq)
	return out
static func claims(doc,public_key=PUBLIC_KEY):
	if not doc is String or doc.length()>4000 or doc.count(".")!=2: return {}
	var parts=doc.split(".")
	var signature=decode(parts[2])
	if signature.size()!=64: return {}
	var key=CryptoKey.new()
	if key.load_from_string(public_key,true)!=OK: return {}
	var digest=(parts[0]+"."+parts[1]).sha256_buffer()
	if not Crypto.new().verify(HashingContext.HASH_SHA256,digest,der_signature(signature),key): return {}
	var data=JSON.new()
	if data.parse(decode(parts[1]).get_string_from_utf8())!=OK or not data.data is Dictionary: return {}
	return data.data
static func identity(record,audience,nonce,now):
	if nonce.is_empty() or record.get("typ")!="join" or record.get("aud")!=audience or record.get("nonce")!=nonce: return ""
	var expires=record.get("exp")
	if not (expires is int or expires is float) or not is_finite(float(expires)) or expires<=now: return ""
	return record.get("nick") if record.get("nick") is String else ""
