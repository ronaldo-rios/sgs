<?php

namespace App\Adms\Models;

use PDO;
use App\Adms\Enum\UserSituation;
use App\Helpers\Pagination;
use App\Helpers\Connection;
use App\Helpers\Flash;
use App\Helpers\SearchFilter;
use Core\Config;

class ListUsersModel
{
    private const LIMIT = 10;
    private PDO $conn;
    private ?string $dataPagination;

    public function __construct()
    {
        $this->conn = Connection::connect(Config::db());
    }

    public function getPagination(): ?string
    {
        return $this->dataPagination;
    }

    public function list(?int $page, ?string $search = null): ?array
    {
        $searchColumns = ['name', 'email'];
        $searchClause = SearchFilter::clause($search, $searchColumns);
        $searchSql = $searchClause !== '' ? " AND {$searchClause}" : '';
        $searchBinds = SearchFilter::binds($search, $searchColumns);

        $pagination = new Pagination(Config::url() . '/users/index', SearchFilter::queryString($search));
        $pagination->condiction($page, self::LIMIT);
        $pagination->paginate($this->countUsers($searchSql, $searchBinds));
        $this->dataPagination = $pagination->getResult();

        $stmt = $this->conn->prepare($this->queryAllUsers($searchSql));
        $stmt->bindValue(':confirmed', UserSituation::CONFIRMED_EMAIL->value, PDO::PARAM_INT);
        $stmt->bindValue(':pending', UserSituation::WAITING_FOR_CONFIRMATION->value, PDO::PARAM_INT);
        $stmt->bindValue(':order_level', $_SESSION['order_level'], PDO::PARAM_INT);
        $stmt->bindValue(':limit', self::LIMIT, PDO::PARAM_INT);
        $stmt->bindValue(':offset', $pagination->getOffset(), PDO::PARAM_INT);
        foreach ($searchBinds as $placeholder => $value) {
            $stmt->bindValue($placeholder, $value, PDO::PARAM_STR);
        }

        $stmt->execute();
        $dataResult = (array) $stmt->fetchAll(PDO::FETCH_ASSOC);

        if(! empty($dataResult)) {
            return $dataResult;
        }

        Flash::danger('Nenhum usuário encontrado!');
        return [];
    }

    private function queryAllUsers(string $searchSql): string
    {
        return "SELECT
                    user.id, user.name, user.email, user.user
                FROM `users` AS user
                INNER JOIN `access_levels` AS access
                    ON user.access_level_id = access.id
                WHERE `user_situation_id` in (:confirmed, :pending)
                    AND access.order_level > :order_level
                    {$searchSql}
                ORDER BY user.name ASC
                LIMIT :limit OFFSET :offset";
    }

    private function countUsers(string $searchSql, array $searchBinds): int
    {
        $sql = "SELECT COUNT(u.id) AS num_result
                    FROM `users` AS u
                    INNER JOIN `access_levels` AS access
                        ON u.access_level_id = access.id
                    WHERE u.user_situation_id IN (:confirmed, :pending)
                    AND access.order_level > :order_level
                    {$searchSql}";

        $stmt = $this->conn->prepare($sql);
        $stmt->bindValue(':confirmed', UserSituation::CONFIRMED_EMAIL->value, PDO::PARAM_INT);
        $stmt->bindValue(':pending', UserSituation::WAITING_FOR_CONFIRMATION->value, PDO::PARAM_INT);
        $stmt->bindValue(':order_level', $_SESSION['order_level'], PDO::PARAM_INT);
        foreach ($searchBinds as $placeholder => $value) {
            $stmt->bindValue($placeholder, $value, PDO::PARAM_STR);
        }
        $stmt->execute();

        if ($stmt->rowCount() > 0) {
            $result = (int) $stmt->fetch(PDO::FETCH_ASSOC)['num_result'];
            return $result;
        }

        return 0;
    }
}