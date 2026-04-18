<?php
require_once 'config.php';

$method = $_SERVER['REQUEST_METHOD'];

switch ($method) {
    case 'GET':
        if (isset($_GET['session_id'])) {
            $stmt = $pdo->prepare("SELECT er.*, s.name as supplier_name FROM evaluation_results er JOIN suppliers s ON er.supplier_id = s.id WHERE er.session_id = ? ORDER BY er.ranking ASC");
            $stmt->execute([$_GET['session_id']]);
            sendResponse($stmt->fetchAll());
        } else {
            $stmt = $pdo->query("SELECT * FROM evaluation_sessions ORDER BY created_at DESC");
            sendResponse($stmt->fetchAll());
        }
        break;

    case 'POST':
        $data = json_decode(file_get_contents("php://input"), true);
        if (empty($data['title']) || empty($data['results'])) {
            sendResponse(["error" => "Title and Results are required"], 400);
        }
        
        $pdo->beginTransaction();
        try {
            $stmt = $pdo->prepare("INSERT INTO evaluation_sessions (title) VALUES (?)");
            $stmt->execute([$data['title']]);
            $sessionId = $pdo->lastInsertId();

            $stmtResult = $pdo->prepare("INSERT INTO evaluation_results (session_id, supplier_id, score, ranking) VALUES (?, ?, ?, ?)");
            foreach ($data['results'] as $res) {
                $stmtResult->execute([$sessionId, $res['supplier_id'], $res['score'], $res['ranking']]);
            }
            $pdo->commit();
            sendResponse(["status" => "success", "session_id" => $sessionId]);
        } catch (Exception $e) {
            $pdo->rollBack();
            sendResponse(["error" => $e->getMessage()], 500);
        }
        break;

    default:
        sendResponse(["error" => "Method not allowed"], 405);
}
?>
