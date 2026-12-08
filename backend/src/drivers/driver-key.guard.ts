import { CanActivate, ExecutionContext, ForbiddenException, Injectable } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';

/**
 * Protects driver-only endpoints (e.g. GPS updates from a future driver app)
 * with a shared secret sent in the "x-driver-key" header.
 */
@Injectable()
export class DriverKeyGuard implements CanActivate {
  constructor(private readonly config: ConfigService) {}

  canActivate(ctx: ExecutionContext): boolean {
    const expected = this.config.get<string>('DRIVER_API_KEY');
    const given = ctx.switchToHttp().getRequest().headers['x-driver-key'];
    if (!expected || given !== expected) throw new ForbiddenException('Invalid driver key');
    return true;
  }
}
