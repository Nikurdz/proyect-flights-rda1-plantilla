import { Get, HttpStatus, Req, Res } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { ApiExcludeEndpoint } from '@nestjs/swagger';
import type { Request, Response } from 'express';
import { AuthClaims, TokenService } from '../../auth/token.service';
import { registrarAccesoDenegado } from '../../common/acceso-denegado';
import { tokenMetricasValido } from '../../common/metrics-auth';
import { ProblemController } from '../../common/problem-controller';
import { ProblemDetailsException } from '../../common/problem-details.exception';
import { crearRegistroPrometheus } from '../../common/prometheus-metrics';

const NO_AUTORIZADO = () => new ProblemDetailsException(HttpStatus.UNAUTHORIZED, 'UNAUTHORIZED', 'Authentication required', 'Provide the metrics token (or an ADMIN access token) as a Bearer token.');

/**
 * `GET /api/v1/metrics`: Prometheus text format. With `METRICS_TOKEN` set the caller must send exactly that Bearer token
 * (constant-time comparison); without it only an ADMIN access token is accepted. Everything else answers 401.
 */
@ProblemController('metrics', 'Sistema')
export class MetricsController {
  private readonly registro = crearRegistroPrometheus();

  constructor(
    private readonly config: ConfigService,
    private readonly tokens: TokenService,
  ) {}

  @Get()
  @ApiExcludeEndpoint()
  async metricas(@Req() request: Request, @Res() response: Response): Promise<void> {
    this.autorizar(request);
    response.setHeader('Content-Type', this.registro.contentType);
    response.setHeader('Cache-Control', 'no-store');
    response.send(await this.registro.metrics());
  }

  private autorizar(request: Request): void {
    const header = request.headers.authorization;
    const presentado = header?.startsWith('Bearer ') ? header.slice('Bearer '.length) : '';
    const configurado = this.config.get<string>('METRICS_TOKEN')?.trim();
    if (!presentado) {
      registrarAccesoDenegado(request, 401, 'token_ausente');
      throw NO_AUTORIZADO();
    }
    if (configurado) {
      if (!tokenMetricasValido(presentado, configurado)) {
        registrarAccesoDenegado(request, 401, 'token_metricas_invalido');
        throw NO_AUTORIZADO();
      }
      return;
    }
    let claims: AuthClaims;
    try {
      claims = this.tokens.verify(presentado);
    } catch (error) {
      registrarAccesoDenegado(request, 401, 'token_invalido');
      throw error;
    }
    if (!claims.roles.includes('ADMIN')) {
      registrarAccesoDenegado(request, 401, 'rol_insuficiente', claims);
      throw NO_AUTORIZADO();
    }
  }
}
