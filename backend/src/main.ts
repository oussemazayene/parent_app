import { Logger } from '@nestjs/common';
import { NestFactory } from '@nestjs/core';
import { DocumentBuilder, SwaggerModule } from '@nestjs/swagger';
import { AppModule } from './app.module';
import { setupApp } from './setup-app';

async function bootstrap() {
  const app = await NestFactory.create(AppModule);
  setupApp(app);

  const swagger = new DocumentBuilder()
    .setTitle('EduRide API')
    .setDescription('REST API for the EduRide parent app: school transport booking and live tracking')
    .setVersion('1.0')
    .addBearerAuth()
    .build();
  SwaggerModule.setup('api/docs', app, SwaggerModule.createDocument(app, swagger));

  const port = parseInt(process.env.PORT ?? '3000', 10);
  // 0.0.0.0 so a phone or emulator on the same network can reach the API.
  await app.listen(port, '0.0.0.0');
  Logger.log(`API ready on http://localhost:${port}/api  (docs: /api/docs)`, 'Bootstrap');
}
bootstrap();
