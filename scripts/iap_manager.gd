extends Node

signal skin_unlocked(skin_id: int, equip: bool)
signal purchases_reset

var billing_client: BillingClient = null

# Paid skins available for purchase. Skin 1 is the free default and isn't sold.
var skin_products = [
	{"id": 2, "sku": "new_player_skin"},
	{"id": 3, "sku": "new_player_skin_astronaut"},
	{"id": 4, "sku": "new_player_skin_pirate_fox"},
	{"id": 5, "sku": "new_player_skin_wizard_owl"},
]

var skin_tokens = {} # sku -> purchase_token

var pending_equip = {} # purchase_token -> bool, whether to auto-equip once acknowledged

func _ready():
	if Engine.has_singleton("GodotGooglePlayBilling"):
		billing_client = BillingClient.new()
		MyUtility.addLogMessage("Android IAP support is enabled.")
		billing_client.connected.connect(_on_connected)
		billing_client.connect_error.connect(_on_connect_error)
		billing_client.disconnected.connect(_on_disconnected)
		billing_client.query_product_details_response.connect(_on_query_product_details_response)
		billing_client.query_purchases_response.connect(_on_query_purchases_response)
		billing_client.on_purchase_updated.connect(_on_purchase_updated)
		billing_client.acknowledge_purchase_response.connect(_on_acknowledge_purchase_response)
		billing_client.consume_purchase_response.connect(_on_consume_purchase_response)
		billing_client.start_connection()
	else:
		MyUtility.addLogMessage("Android IAP support is not available.")

func _skus() -> PackedStringArray:
	var skus = PackedStringArray()
	for product in skin_products:
		skus.append(product.sku)
	return skus

func _sku_for_skin(skin_id: int) -> String:
	for product in skin_products:
		if product.id == skin_id:
			return product.sku
	return ""

func _skin_for_sku(sku: String) -> int:
	for product in skin_products:
		if product.sku == sku:
			return product.id
	return -1

func _on_connected():
	MyUtility.addLogMessage("Connected!")
	billing_client.query_product_details(_skus(), BillingClient.ProductType.INAPP)

func _on_connect_error(response_code, debug_message):
	MyUtility.addLogMessage("Connect error, response code: " + str(response_code) + " " + debug_message)

func _on_disconnected():
	MyUtility.addLogMessage("Disconnected!")

func _on_query_product_details_response(query_result: Dictionary):
	if query_result.response_code == BillingClient.BillingResponseCode.OK:
		MyUtility.addLogMessage("Product details query completed")
		for product in query_result.product_details:
			MyUtility.addLogMessage(str(product))
		billing_client.query_purchases(BillingClient.ProductType.INAPP)
	else:
		MyUtility.addLogMessage("Product details query error, response code: " + str(query_result.response_code) + "\n" +
		"Message: " + str(query_result.debug_message))

func purchase_skin(skin_id: int):
	if billing_client:
		var sku = _sku_for_skin(skin_id)
		if sku.is_empty():
			return
		var response = billing_client.purchase(sku)
		MyUtility.addLogMessage("Purchase attempted, response: " + str(response.response_code))
		if response.response_code != BillingClient.BillingResponseCode.OK:
			MyUtility.addLogMessage("Error purchasing skin")

func reset_purchases():
	if billing_client:
		for sku in skin_tokens.keys():
			billing_client.consume_purchase(skin_tokens[sku])
		skin_tokens.clear()
	purchases_reset.emit()

func _handle_purchase(purchase: Dictionary, auto_equip: bool):
	var purchase_sku = purchase["product_ids"][0]
	var skin_id = _skin_for_sku(purchase_sku)
	if skin_id == -1:
		return
	skin_tokens[purchase_sku] = purchase.purchase_token
	if !purchase.is_acknowledged:
		pending_equip[purchase.purchase_token] = auto_equip
		billing_client.acknowledge_purchase(purchase.purchase_token)
	else:
		skin_unlocked.emit(skin_id, auto_equip)

func _on_purchase_updated(result: Dictionary):
	if result.response_code == BillingClient.BillingResponseCode.OK:
		for purchase in result.purchases:
			MyUtility.addLogMessage("Purchased item with sku: " + str(purchase["product_ids"][0]))
			_handle_purchase(purchase, true)
	else:
		MyUtility.addLogMessage("Purchase error, response code: " + str(result.response_code) + "\n" +
		"Message: " + str(result.debug_message))

func _on_acknowledge_purchase_response(result: Dictionary):
	if result.response_code == BillingClient.BillingResponseCode.OK:
		MyUtility.addLogMessage("Purchase acknowledged successfully!")
		for sku in skin_tokens.keys():
			if skin_tokens[sku] == result.token:
				var auto_equip = pending_equip.get(result.token, false)
				pending_equip.erase(result.token)
				skin_unlocked.emit(_skin_for_sku(sku), auto_equip)
	else:
		MyUtility.addLogMessage("Purchase acknowledgement error, response code: " + str(result.response_code) + "\n" +
		"Message: " + str(result.debug_message) + "\n" + "Purchase token: " + str(result.token))

func _on_query_purchases_response(query_result: Dictionary):
	if query_result.response_code == BillingClient.BillingResponseCode.OK:
		MyUtility.addLogMessage("Query purchases was successful")
		for purchase in query_result.purchases:
			_handle_purchase(purchase, false)
	else:
		MyUtility.addLogMessage("Query purchases failed, response code: " + str(query_result.response_code) + "\n" +
		"Message: " + str(query_result.debug_message))

func _on_consume_purchase_response(result: Dictionary):
	if result.response_code == BillingClient.BillingResponseCode.OK:
		MyUtility.addLogMessage("Purchase consumed successfully")
	else:
		MyUtility.addLogMessage("Purchase consumption error, response code: " + str(result.response_code) + "\n" +
		"Message: " + str(result.debug_message) + "\n" + "Purchase token: " + str(result.token))
