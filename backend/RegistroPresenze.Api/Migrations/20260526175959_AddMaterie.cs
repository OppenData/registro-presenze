using System;
using Microsoft.EntityFrameworkCore.Migrations;
using Npgsql.EntityFrameworkCore.PostgreSQL.Metadata;

#nullable disable

namespace RegistroPresenze.Api.Migrations
{
    /// <inheritdoc />
    public partial class AddMaterie : Migration
    {
        /// <inheritdoc />
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropColumn(
                name: "Materia",
                table: "AssegnazioniDocentiClassi");

            migrationBuilder.AddColumn<long>(
                name: "MateriaId",
                table: "AssegnazioniDocentiClassi",
                type: "bigint",
                nullable: false,
                defaultValue: 0L);

            migrationBuilder.CreateTable(
                name: "Materie",
                columns: table => new
                {
                    Id = table.Column<long>(type: "bigint", nullable: false)
                        .Annotation("Npgsql:ValueGenerationStrategy", NpgsqlValueGenerationStrategy.IdentityByDefaultColumn),
                    Nome = table.Column<string>(type: "text", nullable: false),
                    Descrizione = table.Column<string>(type: "text", nullable: true),
                    Attiva = table.Column<bool>(type: "boolean", nullable: false),
                    CreatedAt = table.Column<DateTime>(type: "timestamp with time zone", nullable: false),
                    UpdatedAt = table.Column<DateTime>(type: "timestamp with time zone", nullable: false)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_Materie", x => x.Id);
                });

            migrationBuilder.CreateIndex(
                name: "IX_AssegnazioniDocentiClassi_MateriaId",
                table: "AssegnazioniDocentiClassi",
                column: "MateriaId");

            migrationBuilder.AddForeignKey(
                name: "FK_AssegnazioniDocentiClassi_Materie_MateriaId",
                table: "AssegnazioniDocentiClassi",
                column: "MateriaId",
                principalTable: "Materie",
                principalColumn: "Id",
                onDelete: ReferentialAction.Cascade);
        }

        /// <inheritdoc />
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropForeignKey(
                name: "FK_AssegnazioniDocentiClassi_Materie_MateriaId",
                table: "AssegnazioniDocentiClassi");

            migrationBuilder.DropTable(
                name: "Materie");

            migrationBuilder.DropIndex(
                name: "IX_AssegnazioniDocentiClassi_MateriaId",
                table: "AssegnazioniDocentiClassi");

            migrationBuilder.DropColumn(
                name: "MateriaId",
                table: "AssegnazioniDocentiClassi");

            migrationBuilder.AddColumn<string>(
                name: "Materia",
                table: "AssegnazioniDocentiClassi",
                type: "text",
                nullable: false,
                defaultValue: "");
        }
    }
}
