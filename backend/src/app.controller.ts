import { Controller, Get } from '@nestjs/common';
import { ApiTags } from '@nestjs/swagger';
import { MapsService } from './maps/maps.service';

@ApiTags('health')
@Controller()
export class AppController {
  constructor(private readonly maps: MapsService) {}

  @Get('health')
  health() {
    return { status: 'ok', googleMaps: this.maps.usesGoogle ? 'enabled' : 'offline-estimates', time: new Date() };
  }
}
