using System;
using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

namespace FoldCraft.API.Migrations
{
    /// <inheritdoc />
    public partial class AddRecapCommunityAndReactions : Migration
    {
        /// <inheritdoc />
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.AddColumn<int>(
                name: "HeartsCount",
                table: "UserMemories",
                type: "int",
                nullable: false,
                defaultValue: 0);

            migrationBuilder.AddColumn<bool>(
                name: "IsPublic",
                table: "UserMemories",
                type: "bit",
                nullable: false,
                defaultValue: false);

            migrationBuilder.AddColumn<int>(
                name: "LikesCount",
                table: "UserMemories",
                type: "int",
                nullable: false,
                defaultValue: 0);

            migrationBuilder.CreateTable(
                name: "MemoryReactions",
                columns: table => new
                {
                    Id = table.Column<int>(type: "int", nullable: false)
                        .Annotation("SqlServer:Identity", "1, 1"),
                    MemoryId = table.Column<int>(type: "int", nullable: false),
                    UserId = table.Column<int>(type: "int", nullable: false),
                    ReactionType = table.Column<string>(type: "nvarchar(10)", maxLength: 10, nullable: false),
                    CreatedAt = table.Column<DateTime>(type: "datetime2", nullable: false)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_MemoryReactions", x => x.Id);
                    table.ForeignKey(
                        name: "FK_MemoryReactions_UserMemories_MemoryId",
                        column: x => x.MemoryId,
                        principalTable: "UserMemories",
                        principalColumn: "Id",
                        onDelete: ReferentialAction.Cascade);
                    table.ForeignKey(
                        name: "FK_MemoryReactions_Users_UserId",
                        column: x => x.UserId,
                        principalTable: "Users",
                        principalColumn: "Id");
                });

            migrationBuilder.CreateIndex(
                name: "IX_MemoryReactions_MemoryId",
                table: "MemoryReactions",
                column: "MemoryId");

            migrationBuilder.CreateIndex(
                name: "IX_MemoryReactions_UserId",
                table: "MemoryReactions",
                column: "UserId");
        }

        /// <inheritdoc />
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropTable(
                name: "MemoryReactions");

            migrationBuilder.DropColumn(
                name: "HeartsCount",
                table: "UserMemories");

            migrationBuilder.DropColumn(
                name: "IsPublic",
                table: "UserMemories");

            migrationBuilder.DropColumn(
                name: "LikesCount",
                table: "UserMemories");
        }
    }
}
