<?php
require_once 'config.php';

$method = $_SERVER['REQUEST_METHOD'];

switch ($method) {
    case 'GET':
        $stmt = $pdo->query("SELECT * FROM criteria ORDER BY id ASC");
        sendResponse($stmt->fetchAll());
        break;

    case 'PUT':
        $data = json_decode(file_get_contents("php://input"), true);
        if (!isset($data['id']) || !isset($data['weight'])) {
            sendResponse(["error" => "ID and Weight are required"], 400);
        }
        $stmt = $pdo->prepare("UPDATE criteria SET weight = ? WHERE id = ?");
        $stmt->execute([$data['weight'], $data['id']]);
        sendResponse(["status" => "success"]);
        break;

    default:
        sendResponse(["error" => "Method not allowed"], 405);
}
?>
