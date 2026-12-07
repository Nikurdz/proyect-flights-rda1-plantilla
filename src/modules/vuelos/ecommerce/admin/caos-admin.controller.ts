import { Get, HttpStatus, Inject, UseGuards } from '@nestjs/common';
import { ApiBearerAuth, ApiExcludeController } from '@nestjs/swagger';
import { JwtAuthGuard } from '../../auth/jwt-auth.guard';
import { Roles, RolesGuard } from '../../auth/roles.guard';
import { circuitos } from '../../common/circuitos';
import { caosActivoPara, configuracionCaos, fallaAlAzar } from '../../common/caos';
import { ProblemController } from '../../common/problem-controller';
import { ProblemDetailsException } from '../../common/problem-details.exception';
import { bulkheads } from '../../common/resiliencia';
import { VUELOS_CONFIG, VuelosConfig } from '../../common/vuelos-config';

/**
 * Resilience drills (ADMIN). `GET /admin/caos/estado` shows the chaos configuration, the state of every outgoing circuit
 * and the bulkhead counters; `GET /admin/caos/flaky` is a deliberately unreliable endpoint (fails with 500 about
 * `CHAOS_FAIL_RATE` of the time) for game days, and answers 404 while chaos is off. Excluded from the OpenAPI document: it is a
 * drill tool, not part of the contract.
 */
@ApiExcludeController()
@ProblemController('admin/caos', 'E-commerce · Back-office')
@UseGuards(JwtAuthGuard, RolesGuard)
@Roles('ADMIN')
@ApiBearerAuth()
export class CaosAdminController {
  constructor(@Inject(VUELOS_CONFIG) private readonly config: VuelosConfig) {}

  @Get('estado')
  estado() {
    const caos = configuracionCaos();
    return {
      caos: { habilitado: caos.enabled, tasaFallo: caos.failRate, latenciaMs: caos.latencyMs, destinos: caos.targets, activoParaStock: caosActivoPara('booking-stock') },
      circuitos: circuitos.todos(),
      peorCircuito: circuitos.peorEstado(),
      bulkheads: bulkheads.todos(),
    };
  }

  @Get('flaky')
  flaky() {
    if (!configuracionCaos().enabled) {
      throw new ProblemDetailsException(HttpStatus.NOT_FOUND, 'NOT_FOUND', 'Not found', 'Chaos injection is disabled.');
    }
    if (fallaAlAzar()) {
      throw new ProblemDetailsException(HttpStatus.INTERNAL_SERVER_ERROR, 'INTERNAL_ERROR', 'Injected failure', 'The chaos drill made this call fail on purpose.');
    }
    return { ok: true, nodo: this.config.nodeId };
  }
}
