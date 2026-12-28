import "@typespec/http";

using Http;

namespace TaskManagement.Common;

/** 入力値エラーの詳細 */
@friendlyName("FieldError")
model FieldError {
  /** エラーとなったフィールド名 */
  field: string;

  /** エラーメッセージ */
  message: string;
}

/**
 * エラーレスポンスの共通形式 (RFC 9457 Problem Details 風)
 */
@friendlyName("ErrorResponse")
@error
model ErrorResponse {
  /** エラー種別を表すコード (例: USER_NOT_FOUND) */
  code: string;

  /** 人が読めるエラーメッセージ */
  message: string;

  /** 入力値エラーの詳細 (バリデーションエラー時のみ) */
  details?: FieldError[];
}

/** 400 Bad Request */
@error
model BadRequestError {
  @statusCode statusCode: 400;
  @body body: ErrorResponse;
}

/** 404 Not Found */
@error
model NotFoundError {
  @statusCode statusCode: 404;
  @body body: ErrorResponse;
}

/** 409 Conflict */
@error
model ConflictError {
  @statusCode statusCode: 409;
  @body body: ErrorResponse;
}
