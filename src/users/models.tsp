import "@typespec/http";

namespace TaskManagement.Users;

/** ユーザー */
@friendlyName("User")
model User {
  /** ユーザーID */
  @visibility(Lifecycle.Read)
  id: int64;

  /** ユーザー名 */
  @minLength(1)
  @maxLength(50)
  name: string;

  /** メールアドレス (一意) */
  @format("email")
  @maxLength(255)
  email: string;

  /** 作成日時 */
  @visibility(Lifecycle.Read)
  createdAt: utcDateTime;

  /** 更新日時 */
  @visibility(Lifecycle.Read)
  updatedAt: utcDateTime;
}

/** ユーザー作成リクエスト */
@friendlyName("CreateUserRequest")
model CreateUserRequest {
  ...PickProperties<User, "name" | "email">;
}

/** ユーザー更新リクエスト (全項目置き換え) */
@friendlyName("UpdateUserRequest")
model UpdateUserRequest {
  ...PickProperties<User, "name" | "email">;
}

/** ユーザー一覧レスポンス */
@friendlyName("UserListResponse")
model UserListResponse {
  /** ユーザーの一覧 */
  items: User[];

  /** ページング情報 */
  pageInfo: Common.PageInfo;
}
