import "@typespec/http";

namespace TaskManagement.Tasks;

/** タスクのステータス */
@friendlyName("TaskStatus")
enum TaskStatus {
  /** 未着手 */
  TODO,

  /** 進行中 */
  IN_PROGRESS,

  /** 完了 */
  DONE,
}

/** タスク */
@friendlyName("Task")
model Task {
  /** タスクID */
  @visibility(Lifecycle.Read)
  id: int64;

  /** タイトル */
  @minLength(1)
  @maxLength(100)
  title: string;

  /** 詳細説明 */
  @maxLength(1000)
  description?: string;

  /** ステータス */
  status: TaskStatus;

  /** 担当ユーザーID (users モジュールのユーザーを ID で参照する) */
  assigneeId?: int64;

  /** 期限日 */
  dueDate?: plainDate;

  /** 作成日時 */
  @visibility(Lifecycle.Read)
  createdAt: utcDateTime;

  /** 更新日時 */
  @visibility(Lifecycle.Read)
  updatedAt: utcDateTime;
}

/** タスク作成リクエスト (status は省略時 TODO) */
@friendlyName("CreateTaskRequest")
model CreateTaskRequest {
  ...PickProperties<Task, "title" | "description" | "assigneeId" | "dueDate">;
}

/** タスク更新リクエスト (全項目置き換え) */
@friendlyName("UpdateTaskRequest")
model UpdateTaskRequest {
  ...PickProperties<
    Task,
    "title" | "description" | "status" | "assigneeId" | "dueDate"
  >;
}

/** タスクのステータス変更リクエスト */
@friendlyName("ChangeTaskStatusRequest")
model ChangeTaskStatusRequest {
  /** 変更後のステータス */
  status: TaskStatus;
}

/** タスク一覧レスポンス */
@friendlyName("TaskListResponse")
model TaskListResponse {
  /** タスクの一覧 */
  items: Task[];

  /** ページング情報 */
  pageInfo: Common.PageInfo;
}
