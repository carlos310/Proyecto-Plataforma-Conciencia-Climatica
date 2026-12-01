import { MigrationInterface, QueryRunner } from "typeorm";

export class AddUserLogicalDelete1795890960000 implements MigrationInterface {
  name = "AddUserLogicalDelete1795890960000";

  async up(queryRunner: QueryRunner): Promise<void> {
    await queryRunner.query(
      'ALTER TABLE "aqua_nova"."usuarios" ADD COLUMN IF NOT EXISTS "usu_activo" boolean NOT NULL DEFAULT true',
    );
  }

  async down(queryRunner: QueryRunner): Promise<void> {
    await queryRunner.query(
      'ALTER TABLE "aqua_nova"."usuarios" DROP COLUMN IF EXISTS "usu_activo"',
    );
  }
}
