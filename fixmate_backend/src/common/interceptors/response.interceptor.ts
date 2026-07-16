import {
  CallHandler,
  ExecutionContext,
  Injectable,
  NestInterceptor,
} from '@nestjs/common';
import { Observable, map } from 'rxjs';
import { ApiSuccessResponse } from '../utils/api-response';

type ResponsePayload = Record<string, unknown>;

@Injectable()
export class ResponseInterceptor implements NestInterceptor<
  unknown,
  ApiSuccessResponse<unknown>
> {
  intercept(
    _context: ExecutionContext,
    next: CallHandler,
  ): Observable<ApiSuccessResponse<unknown>> {
    return next.handle().pipe(map((data) => this.wrapResponse(data)));
  }

  private wrapResponse(data: unknown): ApiSuccessResponse<unknown> {
    if (this.isAlreadyWrapped(data)) {
      return data as ApiSuccessResponse<unknown>;
    }

    if (this.isResponsePayload(data) && 'data' in data) {
      return {
        success: true,
        message: this.getMessage(data),
        data: data.data,
      };
    }

    return {
      success: true,
      message: 'Request successful',
      data,
    };
  }

  private isAlreadyWrapped(data: unknown) {
    return this.isResponsePayload(data) && data.success === true;
  }

  private isResponsePayload(data: unknown): data is ResponsePayload {
    return Boolean(data) && typeof data === 'object';
  }

  private getMessage(data: ResponsePayload) {
    return typeof data.message === 'string'
      ? data.message
      : 'Request successful';
  }
}
