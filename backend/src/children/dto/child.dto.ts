import { ApiProperty, PartialType } from '@nestjs/swagger';
import { IsInt, IsNotEmpty, IsString, Max, Min } from 'class-validator';

export class CreateChildDto {
  @ApiProperty({ example: 'Ahmed' })
  @IsString()
  @IsNotEmpty()
  name: string;

  @ApiProperty({ example: 10 })
  @IsInt()
  @Min(2)
  @Max(20)
  age: number;

  @ApiProperty({ example: 'International School Tunis' })
  @IsString()
  @IsNotEmpty()
  school: string;

  @ApiProperty({ example: '5th Grade' })
  @IsString()
  @IsNotEmpty()
  grade: string;
}

export class UpdateChildDto extends PartialType(CreateChildDto) {}
