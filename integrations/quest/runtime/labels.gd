extends RefCounted
const LINES:=[
"Private test • adults|Test prywatny • dorośli|Privattest • Erwachsene|Prueba privada • adultos|Test privé • adultes|Privétest • volwassenen|Test privato • adulti|Teste privado • adultos",
"Unavailable • play solo|Brak dostępu • graj solo|Nicht verfügbar • Solo|No disponible • solo|Indisponible • solo|Niet beschikbaar • solo|Non disponibile • solo|Indisponível • solo",
"Leave|Wyjdź|Verlassen|Salir|Quitter|Verlaten|Esci|Sair",
"Create|Utwórz|Erstellen|Crear|Créer|Maken|Crea|Criar",
"Invite|Zaproś|Einladen|Invitar|Inviter|Uitnodigen|Invita|Convidar",
"Accept|Przyjmij|Annehmen|Aceptar|Accepter|Accepteren|Accetta|Aceitar",
"Decline|Odrzuć|Ablehnen|Rechazar|Refuser|Weigeren|Rifiuta|Recusar",
"Switch|Przełącznik|Schalter|Interruptor|Interrupteur|Schakelaar|Interruttore|Interruptor",
"Door open|Drzwi otwarte|Tür offen|Puerta abierta|Porte ouverte|Deur open|Porta aperta|Porta aberta",
"Listen|Słuchaj|Zuhören|Escuchar|Écouter|Luisteren|Ascolta|Ouvir",
"Hold left grip to talk|Przytrzymaj lewy chwyt, by mówić|Linken Griff zum Sprechen halten|Mantén agarre izq. para hablar|Maintenir poignée gauche pour parler|Houd linker grip vast om te praten|Tieni la presa sinistra per parlare|Segure a pega esquerda para falar",
"Mute|Wycisz|Stumm|Silenciar|Couper le son|Dempen|Silenzia|Silenciar",
"Block and leave|Zablokuj i wyjdź|Blockieren und gehen|Bloquear y salir|Bloquer et quitter|Blokkeren en weggaan|Blocca ed esci|Bloquear e sair",
"Hide|Ukryj|Ausblenden|Ocultar|Masquer|Verbergen|Nascondi|Ocultar",
"Personal space|Strefa osobista|Abstand|Espacio personal|Espace personnel|Persoonlijke ruimte|Spazio personale|Espaço pessoal",
"Report unavailable • mute|Brak odbiorcy zgłoszeń • wycisz|Melden nicht verfügbar • stumm|Sin informes • silenciar|Signalement indisponible • couper|Melden niet beschikbaar • dempen|Segnalazione assente • silenzia|Denúncia indisponível • silenciar",
"Timed out • solo|Czas minął • solo|Zeit abgelaufen • Solo|Tiempo agotado • solo|Délai expiré • solo|Tijd voorbij • solo|Tempo scaduto • solo|Tempo esgotado • solo",
"Microphone off|Mikrofon wyłączony|Mikrofon aus|Micrófono apagado|Micro coupé|Microfoon uit|Microfono spento|Microfone desligado",
"Speaking|Mówisz|Du sprichst|Hablando|Micro actif|Je spreekt|Stai parlando|A falar",
"Volume|Głośność|Lautstärke|Volumen|Volume|Volume|Volume|Volume",
"Connecting|Łączenie|Verbindung wird hergestellt|Conectando|Connexion|Verbinden|Connessione|A ligar",
"Offline • solo|Offline • solo|Offline • Solo|Sin conexión • solo|Hors ligne • solo|Offline • solo|Offline • solo|Sem ligação • solo"
]
static func word(i:int,language:int)->String:
	return LINES[i].split("|")[clampi(language,0,7)]
