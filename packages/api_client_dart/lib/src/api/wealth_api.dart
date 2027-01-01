//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

import 'dart:async';

import 'package:built_value/json_object.dart';
import 'package:built_value/serializer.dart';
import 'package:dio/dio.dart';

import 'package:simpul_api/src/api_util.dart';
import 'package:simpul_api/src/model/asset.dart';
import 'package:simpul_api/src/model/asset_class.dart';
import 'package:simpul_api/src/model/asset_create.dart';
import 'package:simpul_api/src/model/asset_list.dart';
import 'package:simpul_api/src/model/asset_sale.dart';
import 'package:simpul_api/src/model/asset_sell.dart';
import 'package:simpul_api/src/model/asset_swap.dart';
import 'package:simpul_api/src/model/asset_swap_result.dart';
import 'package:simpul_api/src/model/asset_update.dart';
import 'package:simpul_api/src/model/currency.dart';
import 'package:simpul_api/src/model/market_price.dart';
import 'package:simpul_api/src/model/problem.dart';
import 'package:simpul_api/src/model/wealth_summary.dart';

class WealthApi {

  final Dio _dio;

  final Serializers _serializers;

  const WealthApi(this._dio, this._serializers);

  /// Archive an asset
  /// 
  ///
  /// Parameters:
  /// * [id] 
  /// * [xClient] - Which app sends the request (spec 9.1). Apps always send it; probes and curl may omit it.
  /// * [cancelToken] - A [CancelToken] that can be used to cancel the operation
  /// * [headers] - Can be used to add additional headers to the request
  /// * [extras] - Can be used to add flags to the request
  /// * [validateStatus] - A [ValidateStatus] callback that can be used to determine request success based on the HTTP status of the response
  /// * [onSendProgress] - A [ProgressCallback] that can be used to get the send progress
  /// * [onReceiveProgress] - A [ProgressCallback] that can be used to get the receive progress
  ///
  /// Returns a [Future]
  /// Throws [DioException] if API call or serialization fails
  Future<Response<void>> archiveAsset({ 
    required String id,
    String? xClient,
    CancelToken? cancelToken,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? extra,
    ValidateStatus? validateStatus,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    final _path = r'/assets/{id}/archive'.replaceAll('{' r'id' '}', Uri.encodeComponent(encodeQueryParameter(_serializers, id, const FullType(String)).toString()),);
    final _options = Options(
      method: r'POST',
      headers: <String, dynamic>{
        if (xClient != null) r'X-Client': xClient,
        ...?headers,
      },
      extra: <String, dynamic>{
        'secure': <Map<String, String>>[
          {
            'type': 'http',
            'scheme': 'bearer',
            'name': 'bearerAuth',
          },
        ],
        ...?extra,
      },
      validateStatus: validateStatus,
    );

    final _response = await _dio.request<Object>(
      _path,
      options: _options,
      cancelToken: cancelToken,
      onSendProgress: onSendProgress,
      onReceiveProgress: onReceiveProgress,
    );

    return _response;
  }

  /// Create an asset or a debt (FR-WLT-01)
  /// Quantity and prices are decimal strings: quantity up to 16 integer and 8 decimal digits and above 0, prices up to 16 integer and 4 decimal digits. DEPOSIT and DEBT take quantity 1 (left out means 1); &#x60;maturityDate&#x60; and &#x60;interestRatePct&#x60; (0 to 100, 3 decimals) are for DEPOSIT and DEBT only. Value and cost must stay below 999,999,999,999 minor units. 409 LIMIT_REACHED at 100 active assets (50 for a demo user, BR-41). 
  ///
  /// Parameters:
  /// * [assetCreate] 
  /// * [xClient] - Which app sends the request (spec 9.1). Apps always send it; probes and curl may omit it.
  /// * [cancelToken] - A [CancelToken] that can be used to cancel the operation
  /// * [headers] - Can be used to add additional headers to the request
  /// * [extras] - Can be used to add flags to the request
  /// * [validateStatus] - A [ValidateStatus] callback that can be used to determine request success based on the HTTP status of the response
  /// * [onSendProgress] - A [ProgressCallback] that can be used to get the send progress
  /// * [onReceiveProgress] - A [ProgressCallback] that can be used to get the receive progress
  ///
  /// Returns a [Future] containing a [Response] with a [Asset] as data
  /// Throws [DioException] if API call or serialization fails
  Future<Response<Asset>> createAsset({ 
    required AssetCreate assetCreate,
    String? xClient,
    CancelToken? cancelToken,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? extra,
    ValidateStatus? validateStatus,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    final _path = r'/assets';
    final _options = Options(
      method: r'POST',
      headers: <String, dynamic>{
        if (xClient != null) r'X-Client': xClient,
        ...?headers,
      },
      extra: <String, dynamic>{
        'secure': <Map<String, String>>[
          {
            'type': 'http',
            'scheme': 'bearer',
            'name': 'bearerAuth',
          },
        ],
        ...?extra,
      },
      contentType: 'application/json',
      validateStatus: validateStatus,
    );

    dynamic _bodyData;

    try {
      const _type = FullType(AssetCreate);
      _bodyData = _serializers.serialize(assetCreate, specifiedType: _type);

    } catch(error, stackTrace) {
      throw DioException(
         requestOptions: _options.compose(
          _dio.options,
          _path,
        ),
        type: DioExceptionType.unknown,
        error: error,
        stackTrace: stackTrace,
      );
    }

    final _response = await _dio.request<Object>(
      _path,
      data: _bodyData,
      options: _options,
      cancelToken: cancelToken,
      onSendProgress: onSendProgress,
      onReceiveProgress: onReceiveProgress,
    );

    Asset? _responseData;

    try {
      final rawResponse = _response.data;
      _responseData = rawResponse == null ? null : _serializers.deserialize(
        rawResponse,
        specifiedType: const FullType(Asset),
      ) as Asset;

    } catch (error, stackTrace) {
      throw DioException(
        requestOptions: _response.requestOptions,
        response: _response,
        type: DioExceptionType.unknown,
        error: error,
        stackTrace: stackTrace,
      );
    }

    return Response<Asset>(
      data: _responseData,
      headers: _response.headers,
      isRedirect: _response.isRedirect,
      requestOptions: _response.requestOptions,
      redirects: _response.redirects,
      statusCode: _response.statusCode,
      statusMessage: _response.statusMessage,
      extra: _response.extra,
    );
  }

  /// Price of a coin, or of a gram of gold
  /// ADR-0073. Open to anyone, since setup has no session yet; it says nothing about a user. The answer is at most ten minutes old, or &#x60;stale&#x60; when the source did not answer. Coins come from CoinGecko; gold (&#x60;XAU&#x60;) is the world price of a gram, from gold-api.com. 404 &#x60;NOT_FOUND&#x60; for a symbol that is not followed, 503 &#x60;PRICE_UNAVAILABLE&#x60; when there is no price yet. 
  ///
  /// Parameters:
  /// * [assetClass] 
  /// * [symbol] 
  /// * [xClient] - Which app sends the request (spec 9.1). Apps always send it; probes and curl may omit it.
  /// * [cancelToken] - A [CancelToken] that can be used to cancel the operation
  /// * [headers] - Can be used to add additional headers to the request
  /// * [extras] - Can be used to add flags to the request
  /// * [validateStatus] - A [ValidateStatus] callback that can be used to determine request success based on the HTTP status of the response
  /// * [onSendProgress] - A [ProgressCallback] that can be used to get the send progress
  /// * [onReceiveProgress] - A [ProgressCallback] that can be used to get the receive progress
  ///
  /// Returns a [Future] containing a [Response] with a [MarketPrice] as data
  /// Throws [DioException] if API call or serialization fails
  Future<Response<MarketPrice>> getMarketPrice({ 
    required String assetClass,
    required String symbol,
    String? xClient,
    CancelToken? cancelToken,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? extra,
    ValidateStatus? validateStatus,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    final _path = r'/market/price';
    final _options = Options(
      method: r'GET',
      headers: <String, dynamic>{
        if (xClient != null) r'X-Client': xClient,
        ...?headers,
      },
      extra: <String, dynamic>{
        'secure': <Map<String, String>>[],
        ...?extra,
      },
      validateStatus: validateStatus,
    );

    final _queryParameters = <String, dynamic>{
      r'assetClass': encodeQueryParameter(_serializers, assetClass, const FullType(String)),
      r'symbol': encodeQueryParameter(_serializers, symbol, const FullType(String)),
    };

    final _response = await _dio.request<Object>(
      _path,
      options: _options,
      queryParameters: _queryParameters,
      cancelToken: cancelToken,
      onSendProgress: onSendProgress,
      onReceiveProgress: onReceiveProgress,
    );

    MarketPrice? _responseData;

    try {
      final rawResponse = _response.data;
      _responseData = rawResponse == null ? null : _serializers.deserialize(
        rawResponse,
        specifiedType: const FullType(MarketPrice),
      ) as MarketPrice;

    } catch (error, stackTrace) {
      throw DioException(
        requestOptions: _response.requestOptions,
        response: _response,
        type: DioExceptionType.unknown,
        error: error,
        stackTrace: stackTrace,
      );
    }

    return Response<MarketPrice>(
      data: _responseData,
      headers: _response.headers,
      isRedirect: _response.isRedirect,
      requestOptions: _response.requestOptions,
      redirects: _response.redirects,
      statusCode: _response.statusCode,
      statusMessage: _response.statusMessage,
      extra: _response.extra,
    );
  }

  /// Total investments, debts, net worth, allocation and unrealized PnL (FR-WLT-03, BR-32)
  /// Every figure is in &#x60;displayCurrency&#x60; (default: the user&#39;s base currency). Each account balance and each asset is converted with BR-28 and rounded on its own, then summed. &#x60;fx&#x60; states the rate used: its date, when it was last stored and whether it is stale (older than 4 days); it is null when nothing needed a rate. 503 FX_UNAVAILABLE when a conversion is needed and no rate is stored. Debts carry no PnL. 
  ///
  /// Parameters:
  /// * [xClient] - Which app sends the request (spec 9.1). Apps always send it; probes and curl may omit it.
  /// * [displayCurrency] 
  /// * [cancelToken] - A [CancelToken] that can be used to cancel the operation
  /// * [headers] - Can be used to add additional headers to the request
  /// * [extras] - Can be used to add flags to the request
  /// * [validateStatus] - A [ValidateStatus] callback that can be used to determine request success based on the HTTP status of the response
  /// * [onSendProgress] - A [ProgressCallback] that can be used to get the send progress
  /// * [onReceiveProgress] - A [ProgressCallback] that can be used to get the receive progress
  ///
  /// Returns a [Future] containing a [Response] with a [WealthSummary] as data
  /// Throws [DioException] if API call or serialization fails
  Future<Response<WealthSummary>> getWealthSummary({ 
    String? xClient,
    Currency? displayCurrency,
    CancelToken? cancelToken,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? extra,
    ValidateStatus? validateStatus,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    final _path = r'/wealth/summary';
    final _options = Options(
      method: r'GET',
      headers: <String, dynamic>{
        if (xClient != null) r'X-Client': xClient,
        ...?headers,
      },
      extra: <String, dynamic>{
        'secure': <Map<String, String>>[
          {
            'type': 'http',
            'scheme': 'bearer',
            'name': 'bearerAuth',
          },
        ],
        ...?extra,
      },
      validateStatus: validateStatus,
    );

    final _queryParameters = <String, dynamic>{
      if (displayCurrency != null) r'displayCurrency': encodeQueryParameter(_serializers, displayCurrency, const FullType(Currency)),
    };

    final _response = await _dio.request<Object>(
      _path,
      options: _options,
      queryParameters: _queryParameters,
      cancelToken: cancelToken,
      onSendProgress: onSendProgress,
      onReceiveProgress: onReceiveProgress,
    );

    WealthSummary? _responseData;

    try {
      final rawResponse = _response.data;
      _responseData = rawResponse == null ? null : _serializers.deserialize(
        rawResponse,
        specifiedType: const FullType(WealthSummary),
      ) as WealthSummary;

    } catch (error, stackTrace) {
      throw DioException(
        requestOptions: _response.requestOptions,
        response: _response,
        type: DioExceptionType.unknown,
        error: error,
        stackTrace: stackTrace,
      );
    }

    return Response<WealthSummary>(
      data: _responseData,
      headers: _response.headers,
      isRedirect: _response.isRedirect,
      requestOptions: _response.requestOptions,
      redirects: _response.redirects,
      statusCode: _response.statusCode,
      statusMessage: _response.statusMessage,
      extra: _response.extra,
    );
  }

  /// List assets grouped by class (FR-WLT-04)
  /// Classes come in a fixed order (STOCK, CRYPTO, MUTUAL_FUND, GOLD, DEPOSIT, DEBT), assets oldest first. &#x60;value&#x60;, &#x60;cost&#x60; and &#x60;unrealizedPnl&#x60; are in the asset&#39;s quote currency (BR-30); &#x60;cost&#x60;, &#x60;unrealizedPnl&#x60; and &#x60;unrealizedPnlPct&#x60; are null without &#x60;avgBuyPrice&#x60;. Stocks are in shares; the UI shows lots as shares / 100. 
  ///
  /// Parameters:
  /// * [xClient] - Which app sends the request (spec 9.1). Apps always send it; probes and curl may omit it.
  /// * [assetClass] 
  /// * [includeArchived] 
  /// * [cancelToken] - A [CancelToken] that can be used to cancel the operation
  /// * [headers] - Can be used to add additional headers to the request
  /// * [extras] - Can be used to add flags to the request
  /// * [validateStatus] - A [ValidateStatus] callback that can be used to determine request success based on the HTTP status of the response
  /// * [onSendProgress] - A [ProgressCallback] that can be used to get the send progress
  /// * [onReceiveProgress] - A [ProgressCallback] that can be used to get the receive progress
  ///
  /// Returns a [Future] containing a [Response] with a [AssetList] as data
  /// Throws [DioException] if API call or serialization fails
  Future<Response<AssetList>> listAssets({ 
    String? xClient,
    AssetClass? assetClass,
    bool? includeArchived = false,
    CancelToken? cancelToken,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? extra,
    ValidateStatus? validateStatus,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    final _path = r'/assets';
    final _options = Options(
      method: r'GET',
      headers: <String, dynamic>{
        if (xClient != null) r'X-Client': xClient,
        ...?headers,
      },
      extra: <String, dynamic>{
        'secure': <Map<String, String>>[
          {
            'type': 'http',
            'scheme': 'bearer',
            'name': 'bearerAuth',
          },
        ],
        ...?extra,
      },
      validateStatus: validateStatus,
    );

    final _queryParameters = <String, dynamic>{
      if (assetClass != null) r'assetClass': encodeQueryParameter(_serializers, assetClass, const FullType(AssetClass)),
      if (includeArchived != null) r'includeArchived': encodeQueryParameter(_serializers, includeArchived, const FullType(bool)),
    };

    final _response = await _dio.request<Object>(
      _path,
      options: _options,
      queryParameters: _queryParameters,
      cancelToken: cancelToken,
      onSendProgress: onSendProgress,
      onReceiveProgress: onReceiveProgress,
    );

    AssetList? _responseData;

    try {
      final rawResponse = _response.data;
      _responseData = rawResponse == null ? null : _serializers.deserialize(
        rawResponse,
        specifiedType: const FullType(AssetList),
      ) as AssetList;

    } catch (error, stackTrace) {
      throw DioException(
        requestOptions: _response.requestOptions,
        response: _response,
        type: DioExceptionType.unknown,
        error: error,
        stackTrace: stackTrace,
      );
    }

    return Response<AssetList>(
      data: _responseData,
      headers: _response.headers,
      isRedirect: _response.isRedirect,
      requestOptions: _response.requestOptions,
      redirects: _response.redirects,
      statusCode: _response.statusCode,
      statusMessage: _response.statusMessage,
      extra: _response.extra,
    );
  }

  /// Sell units of an asset into an account (ADR-0040)
  /// Takes &#x60;quantity&#x60; off the asset and posts &#x60;amountMinor&#x60;, what was received in the account&#39;s currency, as an ASSET_SALE journal on Free Funds or on a tracking account, in one transaction (BR-52). A sale is no income (BR-35) and cannot be reversed or amended (409 NOT_REVERSIBLE). Selling all of it archives the asset and leaves its quantity as it was. Without &#x60;note&#x60; the note is the units and the asset. &#x60;Idempotency-Key&#x60; is required; a stale &#x60;version&#x60; is 409 VERSION_CONFLICT. 400 VALIDATION_FAILED: &#x60;quantity&#x60; INVALID or INSUFFICIENT (more than is held), &#x60;amountMinor&#x60; INVALID, &#x60;note&#x60; TOO_LONG, &#x60;id&#x60; NOT_ALLOWED (a DEPOSIT or DEBT). 404 for an asset or account that is not the user&#39;s, 409 ARCHIVED, 409 ACCOUNT_HAS_POCKETS. 
  ///
  /// Parameters:
  /// * [id] 
  /// * [assetSell] 
  /// * [xClient] - Which app sends the request (spec 9.1). Apps always send it; probes and curl may omit it.
  /// * [idempotencyKey] - UUID the client chooses per submission and reuses when it retries it (ADR-0007). Required by every endpoint that creates a journal. Declared optional here because the server answers a missing key with 428 IDEMPOTENCY_KEY_REQUIRED and a malformed one with 400 (field Idempotency-Key). The same key with the same request replays the first response for 24 hours; the same key with another request is 422 IDEMPOTENCY_KEY_REUSED.
  /// * [cancelToken] - A [CancelToken] that can be used to cancel the operation
  /// * [headers] - Can be used to add additional headers to the request
  /// * [extras] - Can be used to add flags to the request
  /// * [validateStatus] - A [ValidateStatus] callback that can be used to determine request success based on the HTTP status of the response
  /// * [onSendProgress] - A [ProgressCallback] that can be used to get the send progress
  /// * [onReceiveProgress] - A [ProgressCallback] that can be used to get the receive progress
  ///
  /// Returns a [Future] containing a [Response] with a [AssetSale] as data
  /// Throws [DioException] if API call or serialization fails
  Future<Response<AssetSale>> sellAsset({ 
    required String id,
    required AssetSell assetSell,
    String? xClient,
    String? idempotencyKey,
    CancelToken? cancelToken,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? extra,
    ValidateStatus? validateStatus,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    final _path = r'/assets/{id}/sell'.replaceAll('{' r'id' '}', Uri.encodeComponent(encodeQueryParameter(_serializers, id, const FullType(String)).toString()),);
    final _options = Options(
      method: r'POST',
      headers: <String, dynamic>{
        if (xClient != null) r'X-Client': xClient,
        if (idempotencyKey != null) r'Idempotency-Key': idempotencyKey,
        ...?headers,
      },
      extra: <String, dynamic>{
        'secure': <Map<String, String>>[
          {
            'type': 'http',
            'scheme': 'bearer',
            'name': 'bearerAuth',
          },
        ],
        ...?extra,
      },
      contentType: 'application/json',
      validateStatus: validateStatus,
    );

    dynamic _bodyData;

    try {
      const _type = FullType(AssetSell);
      _bodyData = _serializers.serialize(assetSell, specifiedType: _type);

    } catch(error, stackTrace) {
      throw DioException(
         requestOptions: _options.compose(
          _dio.options,
          _path,
        ),
        type: DioExceptionType.unknown,
        error: error,
        stackTrace: stackTrace,
      );
    }

    final _response = await _dio.request<Object>(
      _path,
      data: _bodyData,
      options: _options,
      cancelToken: cancelToken,
      onSendProgress: onSendProgress,
      onReceiveProgress: onReceiveProgress,
    );

    AssetSale? _responseData;

    try {
      final rawResponse = _response.data;
      _responseData = rawResponse == null ? null : _serializers.deserialize(
        rawResponse,
        specifiedType: const FullType(AssetSale),
      ) as AssetSale;

    } catch (error, stackTrace) {
      throw DioException(
        requestOptions: _response.requestOptions,
        response: _response,
        type: DioExceptionType.unknown,
        error: error,
        stackTrace: stackTrace,
      );
    }

    return Response<AssetSale>(
      data: _responseData,
      headers: _response.headers,
      isRedirect: _response.isRedirect,
      requestOptions: _response.requestOptions,
      redirects: _response.redirects,
      statusCode: _response.statusCode,
      statusMessage: _response.statusMessage,
      extra: _response.extra,
    );
  }

  /// Move from one holding into another (ADR-0039)
  /// Takes &#x60;fromQuantity&#x60; from one asset and adds &#x60;toQuantity&#x60; to another in one transaction. What arrives counts as bought at the current price of the target, so its &#x60;avgBuyPrice&#x60; becomes the weighted average (4 decimals, half to even); a target without one stays without. The source keeps its &#x60;avgBuyPrice&#x60;; taking all of it archives it and leaves its quantity as it was. Both versions are required: a stale one is 409 VERSION_CONFLICT, so a repeated request never swaps twice. 400 VALIDATION_FAILED: &#x60;toId&#x60; INVALID (the same asset), &#x60;fromId&#x60; or &#x60;toId&#x60; NOT_ALLOWED (a DEPOSIT or DEBT), &#x60;fromQuantity&#x60; or &#x60;toQuantity&#x60; INVALID, &#x60;fromQuantity&#x60; INSUFFICIENT (more than is held). 404 for an asset that is not the user&#39;s, 409 ARCHIVED. It posts nothing to the ledger. 
  ///
  /// Parameters:
  /// * [assetSwap] 
  /// * [xClient] - Which app sends the request (spec 9.1). Apps always send it; probes and curl may omit it.
  /// * [cancelToken] - A [CancelToken] that can be used to cancel the operation
  /// * [headers] - Can be used to add additional headers to the request
  /// * [extras] - Can be used to add flags to the request
  /// * [validateStatus] - A [ValidateStatus] callback that can be used to determine request success based on the HTTP status of the response
  /// * [onSendProgress] - A [ProgressCallback] that can be used to get the send progress
  /// * [onReceiveProgress] - A [ProgressCallback] that can be used to get the receive progress
  ///
  /// Returns a [Future] containing a [Response] with a [AssetSwapResult] as data
  /// Throws [DioException] if API call or serialization fails
  Future<Response<AssetSwapResult>> swapAssets({ 
    required AssetSwap assetSwap,
    String? xClient,
    CancelToken? cancelToken,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? extra,
    ValidateStatus? validateStatus,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    final _path = r'/assets/swap';
    final _options = Options(
      method: r'POST',
      headers: <String, dynamic>{
        if (xClient != null) r'X-Client': xClient,
        ...?headers,
      },
      extra: <String, dynamic>{
        'secure': <Map<String, String>>[
          {
            'type': 'http',
            'scheme': 'bearer',
            'name': 'bearerAuth',
          },
        ],
        ...?extra,
      },
      contentType: 'application/json',
      validateStatus: validateStatus,
    );

    dynamic _bodyData;

    try {
      const _type = FullType(AssetSwap);
      _bodyData = _serializers.serialize(assetSwap, specifiedType: _type);

    } catch(error, stackTrace) {
      throw DioException(
         requestOptions: _options.compose(
          _dio.options,
          _path,
        ),
        type: DioExceptionType.unknown,
        error: error,
        stackTrace: stackTrace,
      );
    }

    final _response = await _dio.request<Object>(
      _path,
      data: _bodyData,
      options: _options,
      cancelToken: cancelToken,
      onSendProgress: onSendProgress,
      onReceiveProgress: onReceiveProgress,
    );

    AssetSwapResult? _responseData;

    try {
      final rawResponse = _response.data;
      _responseData = rawResponse == null ? null : _serializers.deserialize(
        rawResponse,
        specifiedType: const FullType(AssetSwapResult),
      ) as AssetSwapResult;

    } catch (error, stackTrace) {
      throw DioException(
        requestOptions: _response.requestOptions,
        response: _response,
        type: DioExceptionType.unknown,
        error: error,
        stackTrace: stackTrace,
      );
    }

    return Response<AssetSwapResult>(
      data: _responseData,
      headers: _response.headers,
      isRedirect: _response.isRedirect,
      requestOptions: _response.requestOptions,
      redirects: _response.redirects,
      statusCode: _response.statusCode,
      statusMessage: _response.statusMessage,
      extra: _response.extra,
    );
  }

  /// Update an asset
  /// Stale &#x60;version&#x60; answers 409 VERSION_CONFLICT; an archived asset 409 ARCHIVED. Class and quote currency are immutable. An empty string clears &#x60;symbol&#x60;, &#x60;avgBuyPrice&#x60;, &#x60;interestRatePct&#x60; and &#x60;note&#x60;; &#x60;maturityDate&#x60; can be changed but not cleared. A new &#x60;currentPrice&#x60; moves &#x60;priceUpdatedAt&#x60; (FR-WLT-06). 
  ///
  /// Parameters:
  /// * [id] 
  /// * [assetUpdate] 
  /// * [xClient] - Which app sends the request (spec 9.1). Apps always send it; probes and curl may omit it.
  /// * [cancelToken] - A [CancelToken] that can be used to cancel the operation
  /// * [headers] - Can be used to add additional headers to the request
  /// * [extras] - Can be used to add flags to the request
  /// * [validateStatus] - A [ValidateStatus] callback that can be used to determine request success based on the HTTP status of the response
  /// * [onSendProgress] - A [ProgressCallback] that can be used to get the send progress
  /// * [onReceiveProgress] - A [ProgressCallback] that can be used to get the receive progress
  ///
  /// Returns a [Future] containing a [Response] with a [Asset] as data
  /// Throws [DioException] if API call or serialization fails
  Future<Response<Asset>> updateAsset({ 
    required String id,
    required AssetUpdate assetUpdate,
    String? xClient,
    CancelToken? cancelToken,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? extra,
    ValidateStatus? validateStatus,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    final _path = r'/assets/{id}'.replaceAll('{' r'id' '}', Uri.encodeComponent(encodeQueryParameter(_serializers, id, const FullType(String)).toString()),);
    final _options = Options(
      method: r'PATCH',
      headers: <String, dynamic>{
        if (xClient != null) r'X-Client': xClient,
        ...?headers,
      },
      extra: <String, dynamic>{
        'secure': <Map<String, String>>[
          {
            'type': 'http',
            'scheme': 'bearer',
            'name': 'bearerAuth',
          },
        ],
        ...?extra,
      },
      contentType: 'application/json',
      validateStatus: validateStatus,
    );

    dynamic _bodyData;

    try {
      const _type = FullType(AssetUpdate);
      _bodyData = _serializers.serialize(assetUpdate, specifiedType: _type);

    } catch(error, stackTrace) {
      throw DioException(
         requestOptions: _options.compose(
          _dio.options,
          _path,
        ),
        type: DioExceptionType.unknown,
        error: error,
        stackTrace: stackTrace,
      );
    }

    final _response = await _dio.request<Object>(
      _path,
      data: _bodyData,
      options: _options,
      cancelToken: cancelToken,
      onSendProgress: onSendProgress,
      onReceiveProgress: onReceiveProgress,
    );

    Asset? _responseData;

    try {
      final rawResponse = _response.data;
      _responseData = rawResponse == null ? null : _serializers.deserialize(
        rawResponse,
        specifiedType: const FullType(Asset),
      ) as Asset;

    } catch (error, stackTrace) {
      throw DioException(
        requestOptions: _response.requestOptions,
        response: _response,
        type: DioExceptionType.unknown,
        error: error,
        stackTrace: stackTrace,
      );
    }

    return Response<Asset>(
      data: _responseData,
      headers: _response.headers,
      isRedirect: _response.isRedirect,
      requestOptions: _response.requestOptions,
      redirects: _response.redirects,
      statusCode: _response.statusCode,
      statusMessage: _response.statusMessage,
      extra: _response.extra,
    );
  }

}
