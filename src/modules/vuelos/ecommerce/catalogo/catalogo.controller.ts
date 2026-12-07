import { Get, Headers, HttpStatus, Param, Query, Req, Res } from '@nestjs/common';
import { ApiOperation, ApiProduces, ApiResponse } from '@nestjs/swagger';
import type { Request, Response } from 'express';
import { ApiProblemResponses } from '../../common/api-problem-responses';
import { ProblemController } from '../../common/problem-controller';
import { disponibilidadAHal, disponibilidadAJsonLd, negociar, responderNegociado, tarifasAHal, tarifasAJsonLd, TIPOS_NEGOCIABLES } from '../interop/representaciones';
import { CatalogoService } from './catalogo.service';
import {
  DisponibilidadQueryDto,
  DisponibilidadViewDto,
  LocalidadesQueryDto,
  LocalidadViewDto,
  TarifasParamDto,
  TarifasQueryDto,
  TarifasViewDto,
} from './dto/catalogo.dto';

const { BAD_REQUEST, NOT_FOUND, UNPROCESSABLE_ENTITY, SERVICE_UNAVAILABLE } = HttpStatus;

@ProblemController('', 'E-commerce · Búsqueda')
export class CatalogoController {
  constructor(private readonly catalogo: CatalogoService) {}

  @Get('localidades')
  @ApiOperation({ summary: 'Sugerir ciudades y aeropuertos', description: 'RF-SHP-001/002: prefijo sobre código, ciudad y aeropuerto, sin distinguir acentos ni mayúsculas.' })
  @ApiResponse({ status: 200, type: [LocalidadViewDto] })
  @ApiProblemResponses(BAD_REQUEST)
  sugerir(@Query() query: LocalidadesQueryDto) {
    return this.catalogo.sugerirLocalidades(query.q);
  }

  @Get('disponibilidad')
  @ApiOperation({
    summary: 'Buscar vuelos disponibles',
    description:
      'RF-SHP-004..024. Los criterios son los parámetros del enlace profundo (origin, destination, outbound, inbound, adt, chd, inf, trip, cabin, sort). ' +
      'Un trayecto sin vuelos se devuelve vacío con fechas alternativas, no como error. Solo vuelos directos en cabina económica. ' +
      'Con `Accept: application/ld+json` responde un ItemList de schema.org (Flight + Offer); con `application/hal+json`, HAL (_links, _embedded).',
  })
  @ApiProduces(...TIPOS_NEGOCIABLES)
  @ApiResponse({ status: 200, type: DisponibilidadViewDto })
  @ApiProblemResponses(BAD_REQUEST, NOT_FOUND, UNPROCESSABLE_ENTITY, SERVICE_UNAVAILABLE)
  async disponibilidad(
    @Query() query: DisponibilidadQueryDto,
    @Headers('accept') accept: string | undefined,
    @Req() req: Request,
    @Res({ passthrough: true }) res: Response,
  ) {
    const vista = await this.catalogo.buscarDisponibilidad(query);
    return responderNegociado(negociar(accept), res, vista, { ld: () => disponibilidadAJsonLd(vista), hal: () => disponibilidadAHal(vista, req.originalUrl) });
  }

  @Get('itinerarios/:id/tarifas')
  @ApiOperation({ summary: 'Comparar las familias tarifarias de un itinerario', description: 'RF-PRC-002/003/005/009: precios con impuestos por pasajero, condiciones estructuradas y vigencia. Acepta `application/ld+json` (ItemList de Offer, schema.org) y `application/hal+json`.' })
  @ApiProduces(...TIPOS_NEGOCIABLES)
  @ApiResponse({ status: 200, type: TarifasViewDto })
  @ApiProblemResponses(BAD_REQUEST, NOT_FOUND, UNPROCESSABLE_ENTITY, SERVICE_UNAVAILABLE)
  async tarifas(
    @Param() params: TarifasParamDto,
    @Query() query: TarifasQueryDto,
    @Headers('accept') accept: string | undefined,
    @Req() req: Request,
    @Res({ passthrough: true }) res: Response,
  ) {
    const vista = await this.catalogo.tarifasDeItinerario(params.id, query);
    return responderNegociado(negociar(accept), res, vista, { ld: () => tarifasAJsonLd(vista), hal: () => tarifasAHal(vista, req.originalUrl) });
  }
}
