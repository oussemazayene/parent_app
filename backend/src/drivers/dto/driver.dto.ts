import { ApiProperty, ApiPropertyOptional } from '@nestjs/swagger';
import { IsInt, IsLatitude, IsLongitude, IsOptional, IsString, Matches, Max, MaxLength, Min } from 'class-validator';

export class SearchDriversDto {
  @ApiPropertyOptional({ description: 'Filter by city (case-insensitive)', example: 'Tunis' })
  @IsOptional()
  @IsString()
  city?: string;

  @ApiPropertyOptional({ description: 'Free text search on name or car', example: 'Toyota' })
  @IsOptional()
  @IsString()
  q?: string;

  @ApiPropertyOptional({ description: 'Only drivers working at this time (HH:mm)', example: '07:30' })
  @IsOptional()
  @Matches(/^([01]\d|2[0-3]):[0-5]\d$/, { message: 'time must be HH:mm' })
  time?: string;
}

export class CreateReviewDto {
  @ApiProperty({ minimum: 1, maximum: 5, example: 5 })
  @IsInt()
  @Min(1)
  @Max(5)
  rating: number;

  @ApiPropertyOptional({ example: 'Always on time and very kind with children.' })
  @IsOptional()
  @IsString()
  @MaxLength(500)
  comment?: string;
}

export class UpdateLocationDto {
  @ApiProperty({ example: 36.8065 })
  @IsLatitude()
  latitude: number;

  @ApiProperty({ example: 10.1815 })
  @IsLongitude()
  longitude: number;
}
