-- Quiz de fim de unidade: tentativas e perguntas
-- (migração EF 20261229220000_AddUnitQuiz, em versão idempotente: regista-se no histórico,
-- por isso a API não a volta a aplicar no arranque)
BEGIN TRANSACTION;
IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261229220000_AddUnitQuiz'
)
BEGIN
    CREATE TABLE [App].[QuizAttempts] (
        [Id] uniqueidentifier NOT NULL,
        [UserId] uniqueidentifier NOT NULL,
        [UnitId] uniqueidentifier NOT NULL,
        [CompletedAt] datetime2 NULL,
        [Score] int NOT NULL,
        [CreatedAt] datetime2 NOT NULL,
        [UpdatedAt] datetime2 NOT NULL,
        CONSTRAINT [PK_QuizAttempts] PRIMARY KEY ([Id]),
        CONSTRAINT [FK_QuizAttempts_CourseUnits_UnitId] FOREIGN KEY ([UnitId]) REFERENCES [App].[CourseUnits] ([Id]) ON DELETE CASCADE,
        CONSTRAINT [FK_QuizAttempts_Users_UserId] FOREIGN KEY ([UserId]) REFERENCES [Core].[Users] ([Id]) ON DELETE CASCADE
    );
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261229220000_AddUnitQuiz'
)
BEGIN
    CREATE TABLE [App].[QuizQuestions] (
        [Id] uniqueidentifier NOT NULL,
        [AttemptId] uniqueidentifier NOT NULL,
        [SortOrder] int NOT NULL,
        [Kind] nvarchar(20) NOT NULL,
        [PhraseId] uniqueidentifier NOT NULL,
        [Text] nvarchar(1000) NOT NULL,
        [Translation] nvarchar(1000) NOT NULL,
        [Options] nvarchar(max) NULL,
        [Answer] nvarchar(1000) NULL,
        [IsCorrect] bit NOT NULL,
        [Accuracy] int NOT NULL,
        [IsAccepted] bit NOT NULL,
        [CreatedAt] datetime2 NOT NULL,
        [UpdatedAt] datetime2 NOT NULL,
        CONSTRAINT [PK_QuizQuestions] PRIMARY KEY ([Id]),
        CONSTRAINT [FK_QuizQuestions_QuizAttempts_AttemptId] FOREIGN KEY ([AttemptId]) REFERENCES [App].[QuizAttempts] ([Id]) ON DELETE CASCADE
    );
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261229220000_AddUnitQuiz'
)
BEGIN
    CREATE INDEX [IX_QuizAttempts_UnitId] ON [App].[QuizAttempts] ([UnitId]);
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261229220000_AddUnitQuiz'
)
BEGIN
    CREATE INDEX [IX_QuizAttempts_UserId_UnitId] ON [App].[QuizAttempts] ([UserId], [UnitId]);
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261229220000_AddUnitQuiz'
)
BEGIN
    CREATE UNIQUE INDEX [IX_QuizQuestions_AttemptId_SortOrder] ON [App].[QuizQuestions] ([AttemptId], [SortOrder]);
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261229220000_AddUnitQuiz'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20261229220000_AddUnitQuiz', N'10.0.8');
END;

COMMIT;
GO
