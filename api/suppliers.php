<?php
require_once 'config.php';

$method = $_SERVER['REQUEST_METHOD'];

switch ($method) {
    case 'GET':
        if (isset($_GET['id'])) {
            $stmt = $pdo->prepare("SELECT * FROM suppliers WHERE id = ?");
            $stmt->execute([$_GET['id']]);
            $supplier = $stmt->fetch();
            sendResponse($supplier ? $supplier : ["message" => "Supplier not found"]);
        } else {
            $stmt = $pdo->query("SELECT * FROM suppliers ORDER BY id DESC");
            sendResponse($stmt->fetchAll());
        }
        break;

    case 'POST':
        $data = json_decode(file_get_contents("php://input"), true);
        if (empty($data['name'])) {
            sendResponse(["error" => "Name is required"], 400);
        }
        $stmt = $pdo->prepare("INSERT INTO suppliers (name, code, address, phone) VALUES (?, ?, ?, ?)");
        $stmt->execute([$data['name'], $data['code'] ?? null, $data['address'] ?? null, $data['phone'] ?? null]);
        sendResponse(["status" => "success", "id" => $pdo->lastInsertId()]);
        break;

    case 'PUT':
        $data = json_decode(file_get_contents("php://input"), true);
        if (empty($data['id']) || empty($data['name'])) {
            sendResponse(["error" => "ID and Name are required"], 400);
        }
        $stmt = $pdo->prepare("UPDATE suppliers SET name = ?, code = ?, address = ?, phone = ? WHERE id = ?");
        $stmt->execute([$data['name'], $data['code'] ?? null, $data['address'] ?? null, $data['phone'] ?? null, $data['id']]);
        sendResponse(["status" => "success"]);
        break;

    case 'DELETE':
        $id = $_GET['id'] ?? null;
        if (!$id) {
            sendResponse(["error" => "ID is required"], 400);
        }
        $stmt = $pdo->prepare("DELETE FROM suppliers WHERE id = ?");
        $stmt->execute([$id]);
        sendResponse(["status" => "success"]);
        break;

    default:
        sendResponse(["error" => "Method not allowed"], 405);
}
?>
