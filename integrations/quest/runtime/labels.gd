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
"Voice chat|Czat głosowy|Sprachchat|Chat de voz|Chat vocal|Spraakchat|Chat vocale|Chat de voz",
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
"Offline • solo|Offline • solo|Offline • Solo|Sin conexión • solo|Hors ligne • solo|Offline • solo|Offline • solo|Sem ligação • solo",
"Voice unavailable|Głos niedostępny|Sprache nicht verfügbar|Voz no disponible|Voix indisponible|Spraak niet beschikbaar|Voce non disponibile|Voz indisponível",
"Cancel voice|Anuluj głos|Sprachchat abbrechen|Cancelar voz|Annuler le vocal|Spraak annuleren|Annulla voce|Cancelar voz",
"Grant access, then retry|Po zgodzie spróbuj ponownie|Erlauben und erneut versuchen|Permite y reintenta|Autoriser et réessayer|Sta toe en probeer opnieuw|Consenti e riprova|Permitir e tentar de novo"
]
static func word(i:int,language:int)->String:
	var row:PackedStringArray=LINES[i].split("|")
	return row[language] if language>=0 and language<row.size() and not row[language].is_empty() else row[0]
