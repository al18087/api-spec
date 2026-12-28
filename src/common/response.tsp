import "@typespec/http";

using Http;

namespace TaskManagement.Common;

/** 201 Created (作成したリソースの URL を Location ヘッダーに含む) */
model Created<T> {
  ...CreatedResponse; // @statusCode 201
  @header location: string;
  @body body: T;
}
