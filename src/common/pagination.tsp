import "@typespec/http";

using Http;

namespace TaskManagement.Common;

/** ページングのクエリパラメータ */
model PageRequest {
  /** ページ番号 (0始まり) */
  @query
  @minValue(0)
  page?: int32 = 0;

  /** 1ページあたりの件数 */
  @query
  @minValue(1)
  @maxValue(100)
  size?: int32 = 20;
}

/** ページング情報 */
@friendlyName("PageInfo")
model PageInfo {
  /** 現在のページ番号 (0始まり) */
  page: int32;

  /** 1ページあたりの件数 */
  size: int32;

  /** 総件数 */
  totalElements: int64;

  /** 総ページ数 */
  totalPages: int32;
}
