using System;
using Microsoft.EntityFrameworkCore.Migrations;
using Npgsql.EntityFrameworkCore.PostgreSQL.Metadata;

#nullable disable

namespace RegistroPresenze.Api.Migrations
{
    /// <inheritdoc />
    public partial class AddLezioniAssegnazioniDocenti : Migration
    {
        /// <inheritdoc />
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropForeignKey(
                name: "FK_Presenze_Classi_ClasseId",
                table: "Presenze");

            migrationBuilder.DropForeignKey(
                name: "FK_Presenze_Docenti_DocenteId",
                table: "Presenze");

            migrationBuilder.DropIndex(
                name: "IX_Presenze_ClasseId",
                table: "Presenze");

            migrationBuilder.DropColumn(
                name: "ClasseId",
                table: "Presenze");

            migrationBuilder.DropColumn(
                name: "DataLezione",
                table: "Presenze");

            migrationBuilder.DropColumn(
                name: "Materia",
                table: "Docenti");

            migrationBuilder.RenameColumn(
                name: "DocenteId",
                table: "Presenze",
                newName: "LezioneId");

            migrationBuilder.RenameIndex(
                name: "IX_Presenze_DocenteId",
                table: "Presenze",
                newName: "IX_Presenze_LezioneId");

            migrationBuilder.AddColumn<string>(
                name: "Email",
                table: "Studenti",
                type: "text",
                nullable: true);

            migrationBuilder.AddColumn<string>(
                name: "Matricola",
                table: "Studenti",
                type: "text",
                nullable: true);

            migrationBuilder.AddColumn<string>(
                name: "Telefono",
                table: "Studenti",
                type: "text",
                nullable: true);

            migrationBuilder.CreateTable(
                name: "AssegnazioniDocentiClassi",
                columns: table => new
                {
                    Id = table.Column<long>(type: "bigint", nullable: false)
                        .Annotation("Npgsql:ValueGenerationStrategy", NpgsqlValueGenerationStrategy.IdentityByDefaultColumn),
                    DocenteId = table.Column<long>(type: "bigint", nullable: false),
                    ClasseId = table.Column<long>(type: "bigint", nullable: false),
                    Materia = table.Column<string>(type: "text", nullable: false),
                    DataInizio = table.Column<DateOnly>(type: "date", nullable: true),
                    DataFine = table.Column<DateOnly>(type: "date", nullable: true),
                    Attiva = table.Column<bool>(type: "boolean", nullable: false),
                    CreatedAt = table.Column<DateTime>(type: "timestamp with time zone", nullable: false),
                    UpdatedAt = table.Column<DateTime>(type: "timestamp with time zone", nullable: false)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_AssegnazioniDocentiClassi", x => x.Id);
                    table.ForeignKey(
                        name: "FK_AssegnazioniDocentiClassi_Classi_ClasseId",
                        column: x => x.ClasseId,
                        principalTable: "Classi",
                        principalColumn: "Id",
                        onDelete: ReferentialAction.Cascade);
                    table.ForeignKey(
                        name: "FK_AssegnazioniDocentiClassi_Docenti_DocenteId",
                        column: x => x.DocenteId,
                        principalTable: "Docenti",
                        principalColumn: "Id",
                        onDelete: ReferentialAction.Cascade);
                });

            migrationBuilder.CreateTable(
                name: "Lezioni",
                columns: table => new
                {
                    Id = table.Column<long>(type: "bigint", nullable: false)
                        .Annotation("Npgsql:ValueGenerationStrategy", NpgsqlValueGenerationStrategy.IdentityByDefaultColumn),
                    AssegnazioneDocenteClasseId = table.Column<long>(type: "bigint", nullable: false),
                    Data = table.Column<DateOnly>(type: "date", nullable: false),
                    OraInizio = table.Column<TimeOnly>(type: "time without time zone", nullable: false),
                    OraFine = table.Column<TimeOnly>(type: "time without time zone", nullable: false),
                    Argomento = table.Column<string>(type: "text", nullable: true),
                    Aula = table.Column<string>(type: "text", nullable: true),
                    CreatedAt = table.Column<DateTime>(type: "timestamp with time zone", nullable: false),
                    UpdatedAt = table.Column<DateTime>(type: "timestamp with time zone", nullable: false)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_Lezioni", x => x.Id);
                    table.ForeignKey(
                        name: "FK_Lezioni_AssegnazioniDocentiClassi_AssegnazioneDocenteClasse~",
                        column: x => x.AssegnazioneDocenteClasseId,
                        principalTable: "AssegnazioniDocentiClassi",
                        principalColumn: "Id",
                        onDelete: ReferentialAction.Cascade);
                });

            migrationBuilder.CreateIndex(
                name: "IX_AssegnazioniDocentiClassi_ClasseId",
                table: "AssegnazioniDocentiClassi",
                column: "ClasseId");

            migrationBuilder.CreateIndex(
                name: "IX_AssegnazioniDocentiClassi_DocenteId",
                table: "AssegnazioniDocentiClassi",
                column: "DocenteId");

            migrationBuilder.CreateIndex(
                name: "IX_Lezioni_AssegnazioneDocenteClasseId",
                table: "Lezioni",
                column: "AssegnazioneDocenteClasseId");

            migrationBuilder.AddForeignKey(
                name: "FK_Presenze_Lezioni_LezioneId",
                table: "Presenze",
                column: "LezioneId",
                principalTable: "Lezioni",
                principalColumn: "Id",
                onDelete: ReferentialAction.Cascade);
        }

        /// <inheritdoc />
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropForeignKey(
                name: "FK_Presenze_Lezioni_LezioneId",
                table: "Presenze");

            migrationBuilder.DropTable(
                name: "Lezioni");

            migrationBuilder.DropTable(
                name: "AssegnazioniDocentiClassi");

            migrationBuilder.DropColumn(
                name: "Email",
                table: "Studenti");

            migrationBuilder.DropColumn(
                name: "Matricola",
                table: "Studenti");

            migrationBuilder.DropColumn(
                name: "Telefono",
                table: "Studenti");

            migrationBuilder.RenameColumn(
                name: "LezioneId",
                table: "Presenze",
                newName: "DocenteId");

            migrationBuilder.RenameIndex(
                name: "IX_Presenze_LezioneId",
                table: "Presenze",
                newName: "IX_Presenze_DocenteId");

            migrationBuilder.AddColumn<long>(
                name: "ClasseId",
                table: "Presenze",
                type: "bigint",
                nullable: false,
                defaultValue: 0L);

            migrationBuilder.AddColumn<DateOnly>(
                name: "DataLezione",
                table: "Presenze",
                type: "date",
                nullable: false,
                defaultValue: new DateOnly(1, 1, 1));

            migrationBuilder.AddColumn<string>(
                name: "Materia",
                table: "Docenti",
                type: "text",
                nullable: true);

            migrationBuilder.CreateIndex(
                name: "IX_Presenze_ClasseId",
                table: "Presenze",
                column: "ClasseId");

            migrationBuilder.AddForeignKey(
                name: "FK_Presenze_Classi_ClasseId",
                table: "Presenze",
                column: "ClasseId",
                principalTable: "Classi",
                principalColumn: "Id",
                onDelete: ReferentialAction.Cascade);

            migrationBuilder.AddForeignKey(
                name: "FK_Presenze_Docenti_DocenteId",
                table: "Presenze",
                column: "DocenteId",
                principalTable: "Docenti",
                principalColumn: "Id",
                onDelete: ReferentialAction.Cascade);
        }
    }
}
