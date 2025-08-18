extends Node

signal new_skin_unlocked

var google_payments = null

func _ready():
	if Engine.has_singleton("GodotGooglePlayBilling"):
		google_payments = Engine.get_singleton("GodotGooglePlayBilling")
		MyUtility.add_log_msg("Andoird IAP support enabled")
		
		google_payments.connected.connect(_on_google_payments_connected)
		google_payments.connect_error.connect(_on_google_payments_connect_error)
		google_payments.disconnected.connect(_on_google_payments_disconnected)
		
		google_payments.startConnection()
	else:
		MyUtility.add_log_msg("Andoird IAP support not available")	

func purchase_skin():
	new_skin_unlocked.emit()

func _on_google_payments_connected():
	MyUtility.add_log_msg("Connected to Google payments")	

func _on_google_payments_connect_error(response_id: int, debug_msg: String):
	MyUtility.add_log_msg("Connection error during Google payments: " + str(response_id) + " - " + debug_msg)	
		
func _on_google_payments_disconnected():
	MyUtility.add_log_msg("Disconnected from Google payments")	
