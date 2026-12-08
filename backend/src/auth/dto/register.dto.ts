import { ApiProperty } from '@nestjs/swagger';
import { IsEmail, IsNotEmpty, IsOptional, IsString, MinLength } from 'class-validator';

export class RegisterDto {
  @ApiProperty({ example: 'Oussema Zayene' })
  @IsString()
  @IsNotEmpty()
  fullName: string;

  @ApiProperty({ example: 'parent@email.com' })
  @IsEmail()
  email: string;

  @ApiProperty({ example: '+216 99 999 999', required: false })
  @IsOptional()
  @IsString()
  phone?: string;

  @ApiProperty({ example: 'Rue de Marseille, Tunis', required: false })
  @IsOptional()
  @IsString()
  address?: string;

  @ApiProperty({ example: 'Tunis', required: false })
  @IsOptional()
  @IsString()
  city?: string;

  @ApiProperty({ example: 'secret123', minLength: 6 })
  @IsString()
  @MinLength(6)
  password: string;
}
