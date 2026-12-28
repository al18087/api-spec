import "@typespec/http";
import "@typespec/openapi";
import "../common/main.tsp";
import "./models.tsp";

using Http;
using OpenAPI;
using TaskManagement.Common;

namespace TaskManagement.Tasks;

/** タスク一覧の絞り込み条件 */
model TaskSearchQuery {
  /** ステータスで絞り込む */
  @query status?: TaskStatus;

  /** 担当ユーザーIDで絞り込む */
  @query assigneeId?: int64;
}

@route("/tasks")
@tag("Tasks")
interface TasksApi {
  /** タスク一覧を取得する */
  @get
  @operationId("listTasks")
  list(...TaskSearchQuery, ...PageRequest): TaskListResponse | BadRequestError;

  /** タスクを作成する */
  @post
  @operationId("createTask")
  create(@body body: CreateTaskRequest): Created<Task> | BadRequestError;

  /** タスクを取得する */
  @get
  @operationId("getTask")
  get(@path taskId: int64): Task | NotFoundError;

  /** タスクを更新する */
  @put
  @operationId("updateTask")
  update(@path taskId: int64, @body body: UpdateTaskRequest):
    | Task
    | BadRequestError
    | NotFoundError;

  /** タスクのステータスを変更する */
  @patch(#{ implicitOptionality: false })
  @route("/{taskId}/status")
  @operationId("changeTaskStatus")
  changeStatus(@path taskId: int64, @body body: ChangeTaskStatusRequest):
    | Task
    | BadRequestError
    | NotFoundError;

  /** タスクを削除する */
  @delete
  @operationId("deleteTask")
  delete(@path taskId: int64): NoContentResponse | NotFoundError;
}
