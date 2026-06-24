using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

namespace FoldCraft.API.Migrations
{
    /// <inheritdoc />
    public partial class AddSadHahaReactions : Migration
    {
        /// <inheritdoc />
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.AddColumn<int>(
                name: "HahasCount",
                table: "UserMemories",
                type: "int",
                nullable: false,
                defaultValue: 0);

            migrationBuilder.AddColumn<int>(
                name: "SadsCount",
                table: "UserMemories",
                type: "int",
                nullable: false,
                defaultValue: 0);
        }

        /// <inheritdoc />
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropColumn(
                name: "HahasCount",
                table: "UserMemories");

            migrationBuilder.DropColumn(
                name: "SadsCount",
                table: "UserMemories");
        }
    }
}
