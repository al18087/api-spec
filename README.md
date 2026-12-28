# api-spec

TypeSpec で API スキーマを定義し、OpenAPI 3.0 (`openapi/openapi.yaml`) を生成するプロジェクト。
**スキーマ (TypeSpec) が唯一の正 (Single Source of Truth)** で、バックエンド・フロントエンドは生成された `openapi.yaml` からコードを生成して使う。

```
TypeSpec (*.tsp) ──tsp compile──▶ openapi/openapi.yaml ──openapi-generator──▶ backend (Spring Boot)
                                                         └──(将来)──────────▶ frontend
```

## 必要なもの

- Node.js 20 以上
- (推奨) VS Code 拡張 `TypeSpec for VS Code`

## コマンド

| コマンド | 内容 |
| --- | --- |
| `npm install` | 依存パッケージのインストール |
| `npm run build` | TypeSpec をコンパイルして `openapi/openapi.yaml` を生成 |
| `npm run watch` | ファイル変更を監視して自動で再生成 |
| `npm run format` | `.tsp` ファイルを整形 |
| `npm run format:check` | 整形されているかチェック (CI 向け) |

## ディレクトリ構成

```
api-spec/
├── main.tsp              # エントリポイント (@service, サーバー情報, 各モジュールの import)
├── tspconfig.yaml        # コンパイラ / emitter 設定
├── src/
│   ├── common/           # モジュール横断の共通定義
│   │   ├── errors.tsp    #   エラーレスポンス (400/404/409)
│   │   └── pagination.tsp#   ページング (クエリ / レスポンス)
│   ├── users/            # users モジュール
│   │   ├── models.tsp    #   モデル (User, リクエスト/レスポンス)
│   │   └── routes.tsp    #   エンドポイント (/users)
│   └── tasks/            # tasks モジュール
│       ├── models.tsp
│       └── routes.tsp    #   エンドポイント (/tasks)
└── openapi/
    └── openapi.yaml      # 生成物 (手で編集しない)
```

バックエンドのモジュラーモノリスのモジュールに合わせて、**1 モジュール = 1 ディレクトリ = 1 namespace = 1 tag** にしている。
モジュールを追加するときは `src/<module>/` を作って `main.tsp` から import する。

## API 一覧

### Users

| Method | Path | operationId | 説明 |
| --- | --- | --- | --- |
| GET | `/users` | listUsers | ユーザー一覧 (ページング) |
| POST | `/users` | createUser | ユーザー作成 (201 + Location) |
| GET | `/users/{userId}` | getUser | ユーザー取得 |
| PUT | `/users/{userId}` | updateUser | ユーザー更新 |
| DELETE | `/users/{userId}` | deleteUser | ユーザー削除 (204) |

### Tasks

| Method | Path | operationId | 説明 |
| --- | --- | --- | --- |
| GET | `/tasks` | listTasks | タスク一覧 (status / assigneeId で絞り込み、ページング) |
| POST | `/tasks` | createTask | タスク作成 (201 + Location) |
| GET | `/tasks/{taskId}` | getTask | タスク取得 |
| PUT | `/tasks/{taskId}` | updateTask | タスク更新 |
| PATCH | `/tasks/{taskId}/status` | changeTaskStatus | ステータス変更 |
| DELETE | `/tasks/{taskId}` | deleteTask | タスク削除 (204) |

エラーは共通で `ErrorResponse { code, message, details? }` を返す。

## 設計上のポイント (バックエンドでの生成を意識した工夫)

- **`@operationId`**: 明示しないと `UsersApi_list` のような ID になる。Java のメソッド名 (`listUsers()`) になるので明示している。
- **`@friendlyName`**: サブ namespace のモデルは `Users.User` という名前で出力され、Java では `UsersUser` クラスになってしまう。`@friendlyName("User")` で `User` にしている。
  そのため、**モジュールをまたいでモデル名が重複しないように**すること。
- **`@tag`**: openapi-generator の `useTags=true` で tag ごとに `UsersApi` / `TasksApi` インターフェースが生成され、モジュールごとの presentation 層で実装できる。
- **`@visibility(Lifecycle.Read)`**: `id` や `createdAt` を読み取り専用 (`readOnly: true`) にしている。リクエスト用モデルは `PickProperties` で必要な項目だけを取り出している。
- **モジュール間の参照は ID のみ**: `Task.assigneeId` は `User` モデルを埋め込まずに ID で参照する。モジュラーモノリスでモジュールを疎結合に保つため。
- **OpenAPI 3.0 で出力**: openapi-generator (Spring) との互換性を優先して `3.0.0` を出力している (`tspconfig.yaml` で 3.1 にも変更できる)。

## バックエンド (Spring Boot + Gradle) での使い方 (参考)

`api-backend` 側で [OpenAPI Generator Gradle Plugin](https://github.com/OpenAPITools/openapi-generator/tree/master/modules/openapi-generator-gradle-plugin) を使い、このファイルからインターフェースとモデルを生成する。

```kotlin
// build.gradle.kts (例)
plugins {
    id("org.openapi.generator") version "7.x.x"
}

openApiGenerate {
    generatorName.set("spring")
    inputSpec.set("$rootDir/../api-spec/openapi/openapi.yaml")
    outputDir.set(layout.buildDirectory.dir("generated/openapi").get().asFile.path)
    apiPackage.set("com.example.taskmanagement.api")
    modelPackage.set("com.example.taskmanagement.api.model")
    configOptions.set(
        mapOf(
            "interfaceOnly" to "true",   // Controller はインターフェースのみ生成し、自分で実装する
            "useSpringBoot3" to "true",
            "useJakartaEe" to "true",
            "useTags" to "true",          // tag 単位 (UsersApi / TasksApi) で生成
            "openApiNullable" to "false",
            "skipDefaultInterface" to "true",
        )
    )
}
```

presentation 層の Controller で生成された `UsersApi` / `TasksApi` を `implements` し、生成モデル (DTO) と domain モデルの変換は presentation 層で行う想定。

## 開発の流れ

1. `src/**/*.tsp` を編集する
2. `npm run build` で `openapi/openapi.yaml` を再生成する
3. 差分 (`openapi.yaml`) をレビューしてコミットする
4. バックエンドで `./gradlew openApiGenerate` (またはビルド) してコードを再生成し、コンパイルエラーになった箇所を実装する
