<?php

namespace App\Adms\Models;

use PDO;
use App\Helpers\Pagination;
use App\Helpers\Connection;
use App\Helpers\Flash;
use App\Helpers\SearchFilter;
use Core\Config;

class ListPagesModel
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
        $searchColumns = ['name_page'];
        $searchClause = SearchFilter::clause($search, $searchColumns);
        $searchSql = $searchClause !== '' ? " WHERE {$searchClause}" : '';
        $searchBinds = SearchFilter::binds($search, $searchColumns);

        $pagination = new Pagination(Config::url() . '/pages/index', SearchFilter::queryString($search));
        $pagination->condiction($page, self::LIMIT);
        $pagination->paginate($this->countPages($searchSql, $searchBinds));
        $this->dataPagination = $pagination->getResult();

        $stmt = $this->conn->prepare($this->queryAllPages($searchSql));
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

        Flash::danger('Nenhuma página encontrada!');
        return [];
    }

    private function queryAllPages(string $searchSql): string
    {
        return "SELECT p.`id`, p.`name_page`, p.`active_status`,
                       pt.`type_name`, pm.`name_module` AS module_name
                FROM `pages` p
                INNER JOIN `page_types` pt ON pt.`id` = p.`page_type_id`
                INNER JOIN `page_modules` pm ON pm.`id` = p.`page_module_id`
                {$searchSql}
                ORDER BY p.`name_page`
                LIMIT :limit OFFSET :offset";
    }

    private function countPages(string $searchSql, array $searchBinds): int
    {
        $sql = "SELECT COUNT(`id`) AS num_result
                    FROM `pages`
                    {$searchSql}";

        $stmt = $this->conn->prepare($sql);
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
