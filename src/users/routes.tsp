import "@typespec/http";
import "@typespec/openapi";
import "../common/main.tsp";
import "./models.tsp";

using Http;
using OpenAPI;
using TaskManagement.Common;

namespace TaskManagement.Users;

@route("/users")
@tag("Users")
interface UsersApi {
  /** ユーザー一覧を取得する */
  @get
  @operationId("listUsers")
  list(...PageRequest): UserListResponse | BadRequestError;

  /** ユーザーを作成する */
  @post
  @operationId("createUser")
  create(@body body: CreateUserRequest):
    | Created<User>
    | BadRequestError
    | ConflictError;

  /** ユーザーを取得する */
  @get
  @operationId("getUser")
  get(@path userId: int64): User | NotFoundError;

  /** ユーザーを更新する */
  @put
  @operationId("updateUser")
  update(@path userId: int64, @body body: UpdateUserRequest):
    | User
    | BadRequestError
    | NotFoundError
    | ConflictError;

  /** ユーザーを削除する */
  @delete
  @operationId("deleteUser")
  delete(@path userId: int64): NoContentResponse | NotFoundError;
}
