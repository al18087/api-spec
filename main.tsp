import "@typespec/http";
import "@typespec/rest";
import "@typespec/openapi";
import "@typespec/openapi3";

import "./src/common/main.tsp";
import "./src/users/main.tsp";
import "./src/tasks/main.tsp";

using Http;
using OpenAPI;

/**
 * スキーマ駆動開発の学習用 タスク管理API。
 *
 * モジュラーモノリスの各モジュール(users / tasks)ごとに namespace と tag を分けている。
 * openapi-generator の `useTags=true` で、tag 単位に API インターフェースが生成される。
 */
@service(#{ title: "Task Management API" })
@info(#{ version: "1.0.0" })
@server("http://localhost:8080", "ローカル開発環境")
namespace TaskManagement;
