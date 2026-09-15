using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

namespace RegistroPresenze.Api.Migrations
{
    /// <inheritdoc />
    public partial class AddUniquePresenzaStudenteLezione : Migration
    {
        /// <inheritdoc />
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropIndex(
                name: "IX_Presenze_StudenteId",
                table: "Presenze");

            migrationBuilder.CreateIndex(
                name: "IX_Presenze_StudenteId_LezioneId",
                table: "Presenze",
                columns: new[] { "StudenteId", "LezioneId" },
                unique: true);
        }

        /// <inheritdoc />
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropIndex(
                name: "IX_Presenze_StudenteId_LezioneId",
                table: "Presenze");

            migrationBuilder.CreateIndex(
                name: "IX_Presenze_StudenteId",
                table: "Presenze",
                column: "StudenteId");
        }
    }
}
