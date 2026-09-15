using System;
using Microsoft.EntityFrameworkCore.Migrations;
using Npgsql.EntityFrameworkCore.PostgreSQL.Metadata;

#nullable disable

namespace RegistroPresenze.Api.Migrations
{
    /// <inheritdoc />
    public partial class AddCorsi : Migration
    {
        /// <inheritdoc />
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.AddColumn<long>(
                name: "CorsoId",
                table: "Classi",
                type: "bigint",
                nullable: false,
                defaultValue: 0L);

            migrationBuilder.CreateTable(
                name: "Corsi",
                columns: table => new
                {
                    Id = table.Column<long>(type: "bigint", nullable: false)
                        .Annotation("Npgsql:ValueGenerationStrategy", NpgsqlValueGenerationStrategy.IdentityByDefaultColumn),
                    Nome = table.Column<string>(type: "text", nullable: false),
                    Codice = table.Column<string>(type: "text", nullable: true),
                    Descrizione = table.Column<string>(type: "text", nullable: true),
                    Attivo = table.Column<bool>(type: "boolean", nullable: false),
                    CreatedAt = table.Column<DateTime>(type: "timestamp with time zone", nullable: false),
                    UpdatedAt = table.Column<DateTime>(type: "timestamp with time zone", nullable: false)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_Corsi", x => x.Id);
                });

            migrationBuilder.CreateIndex(
                name: "IX_Classi_CorsoId",
                table: "Classi",
                column: "CorsoId");

            migrationBuilder.AddForeignKey(
                name: "FK_Classi_Corsi_CorsoId",
                table: "Classi",
                column: "CorsoId",
                principalTable: "Corsi",
                principalColumn: "Id",
                onDelete: ReferentialAction.Restrict);
        }

        /// <inheritdoc />
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropForeignKey(
                name: "FK_Classi_Corsi_CorsoId",
                table: "Classi");

            migrationBuilder.DropTable(
                name: "Corsi");

            migrationBuilder.DropIndex(
                name: "IX_Classi_CorsoId",
                table: "Classi");

            migrationBuilder.DropColumn(
                name: "CorsoId",
                table: "Classi");
        }
    }
}
