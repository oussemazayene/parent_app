import { ApiProperty, ApiPropertyOptional } from '@nestjs/swagger';
import { IsDateString, IsLatitude, IsLongitude, IsNotEmpty, IsOptional, IsString, IsUUID, Matches, MaxLength } from 'class-validator';

export class CreateBookingDto {
  @ApiProperty()
  @IsUUID()
  driverId: string;

  @ApiProperty()
  @IsUUID()
  childId: string;

  @ApiProperty({ example: '12 Rue de Marseille, Tunis' })
  @IsString()
  @IsNotEmpty()
  pickupAddress: string;

  @ApiProperty({ example: 'International School Tunis' })
  @IsString()
  @IsNotEmpty()
  destination: string;

  @ApiProperty({ example: '2026-12-10', description: 'YYYY-MM-DD' })
  @IsDateString({ strict: true })
  date: string;

  @ApiProperty({ example: '07:30', description: 'HH:mm (24h)' })
  @Matches(/^([01]\d|2[0-3]):[0-5]\d$/, { message: 'time must be HH:mm' })
  time: string;

  @ApiPropertyOptional()
  @IsOptional()
  @IsString()
  @MaxLength(1000)
  notes?: string;

  @ApiPropertyOptional({ description: 'Pickup GPS position if the app already knows it (skips geocoding)' })
  @IsOptional()
  @IsLatitude()
  pickupLat?: number;

  @ApiPropertyOptional()
  @IsOptional()
  @IsLongitude()
  pickupLng?: number;
}
