import { Body, Controller, Get, Param, ParseUUIDPipe, Patch, Post, Query, UseGuards } from '@nestjs/common';
import { ApiBearerAuth, ApiHeader, ApiTags } from '@nestjs/swagger';
import { JwtAuthGuard } from '../auth/jwt-auth.guard';
import { AuthUser, CurrentUser } from '../common/current-user.decorator';
import { DriverKeyGuard } from './driver-key.guard';
import { DriversService } from './drivers.service';
import { CreateReviewDto, SearchDriversDto, UpdateLocationDto } from './dto/driver.dto';

@ApiTags('drivers')
@Controller('drivers')
export class DriversController {
  constructor(private readonly drivers: DriversService) {}

  @Get()
  @ApiBearerAuth()
  @UseGuards(JwtAuthGuard)
  search(@Query() filters: SearchDriversDto) {
    return this.drivers.search(filters);
  }

  @Get(':id')
  @ApiBearerAuth()
  @UseGuards(JwtAuthGuard)
  findOne(@Param('id', ParseUUIDPipe) id: string) {
    return this.drivers.findOne(id);
  }

  @Get(':id/reviews')
  @ApiBearerAuth()
  @UseGuards(JwtAuthGuard)
  reviews(@Param('id', ParseUUIDPipe) id: string) {
    return this.drivers.listReviews(id);
  }

  @Post(':id/reviews')
  @ApiBearerAuth()
  @UseGuards(JwtAuthGuard)
  addReview(@CurrentUser() user: AuthUser, @Param('id', ParseUUIDPipe) id: string, @Body() dto: CreateReviewDto) {
    return this.drivers.addReview(id, user.id, dto);
  }

  /** Called by the driver's phone to report its GPS position. */
  @Patch(':id/location')
  @ApiHeader({ name: 'x-driver-key', required: true })
  @UseGuards(DriverKeyGuard)
  updateLocation(@Param('id', ParseUUIDPipe) id: string, @Body() dto: UpdateLocationDto) {
    return this.drivers.updateLocation(id, dto);
  }
}
