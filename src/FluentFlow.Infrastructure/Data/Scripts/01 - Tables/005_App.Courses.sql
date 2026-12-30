-- Cursos: unidades, aulas, frases, progresso e treino
-- (migração EF 20261229190000_AddCourses, em versão idempotente: regista-se no histórico,
-- por isso a API não a volta a aplicar no arranque)
BEGIN TRANSACTION;
IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261229190000_AddCourses'
)
BEGIN
    ALTER TABLE [App].[Cards] ADD [LessonPhraseId] uniqueidentifier NULL;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261229190000_AddCourses'
)
BEGIN
    CREATE TABLE [App].[Courses] (
        [Id] uniqueidentifier NOT NULL,
        [UserId] uniqueidentifier NOT NULL,
        [ExternalId] nvarchar(100) NOT NULL,
        [Title] nvarchar(200) NOT NULL,
        [Language] nvarchar(10) NOT NULL,
        [NativeLanguage] nvarchar(10) NOT NULL,
        [DeckId] uniqueidentifier NULL,
        [CreatedAt] datetime2 NOT NULL,
        [UpdatedAt] datetime2 NOT NULL,
        CONSTRAINT [PK_Courses] PRIMARY KEY ([Id]),
        CONSTRAINT [FK_Courses_Decks_DeckId] FOREIGN KEY ([DeckId]) REFERENCES [App].[Decks] ([Id]) ON DELETE NO ACTION,
        CONSTRAINT [FK_Courses_Users_UserId] FOREIGN KEY ([UserId]) REFERENCES [Core].[Users] ([Id]) ON DELETE NO ACTION
    );
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261229190000_AddCourses'
)
BEGIN
    CREATE TABLE [App].[CourseUnits] (
        [Id] uniqueidentifier NOT NULL,
        [CourseId] uniqueidentifier NOT NULL,
        [Wave] int NOT NULL,
        [Number] int NOT NULL,
        [Title] nvarchar(200) NOT NULL,
        [CreatedAt] datetime2 NOT NULL,
        [UpdatedAt] datetime2 NOT NULL,
        CONSTRAINT [PK_CourseUnits] PRIMARY KEY ([Id]),
        CONSTRAINT [FK_CourseUnits_Courses_CourseId] FOREIGN KEY ([CourseId]) REFERENCES [App].[Courses] ([Id]) ON DELETE CASCADE
    );
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261229190000_AddCourses'
)
BEGIN
    CREATE TABLE [App].[CourseLessons] (
        [Id] uniqueidentifier NOT NULL,
        [UnitId] uniqueidentifier NOT NULL,
        [ExternalId] nvarchar(100) NOT NULL,
        [Type] nvarchar(20) NOT NULL,
        [Title] nvarchar(200) NOT NULL,
        [Day] int NOT NULL,
        [SortOrder] int NOT NULL,
        [DurationMs] int NOT NULL,
        [CreatedAt] datetime2 NOT NULL,
        [UpdatedAt] datetime2 NOT NULL,
        CONSTRAINT [PK_CourseLessons] PRIMARY KEY ([Id]),
        CONSTRAINT [FK_CourseLessons_CourseUnits_UnitId] FOREIGN KEY ([UnitId]) REFERENCES [App].[CourseUnits] ([Id]) ON DELETE CASCADE
    );
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261229190000_AddCourses'
)
BEGIN
    CREATE TABLE [App].[LessonAssets] (
        [Id] uniqueidentifier NOT NULL,
        [LessonId] uniqueidentifier NOT NULL,
        [Kind] nvarchar(20) NOT NULL,
        [StoragePath] nvarchar(500) NOT NULL,
        [Sha256] nvarchar(64) NOT NULL,
        [SizeBytes] bigint NOT NULL,
        [DurationMs] int NOT NULL,
        [SortOrder] int NOT NULL,
        [CreatedAt] datetime2 NOT NULL,
        [UpdatedAt] datetime2 NOT NULL,
        CONSTRAINT [PK_LessonAssets] PRIMARY KEY ([Id]),
        CONSTRAINT [FK_LessonAssets_CourseLessons_LessonId] FOREIGN KEY ([LessonId]) REFERENCES [App].[CourseLessons] ([Id]) ON DELETE CASCADE
    );
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261229190000_AddCourses'
)
BEGIN
    CREATE TABLE [App].[LessonPhrases] (
        [Id] uniqueidentifier NOT NULL,
        [LessonId] uniqueidentifier NOT NULL,
        [ExternalId] nvarchar(100) NOT NULL,
        [SortOrder] int NOT NULL,
        [Text] nvarchar(1000) NOT NULL,
        [Translation] nvarchar(1000) NULL,
        [AudioPath] nvarchar(500) NULL,
        [GroupKey] nvarchar(100) NULL,
        [Source] nvarchar(20) NOT NULL,
        [NeedsReview] bit NOT NULL,
        [IsEdited] bit NOT NULL,
        [CreatedAt] datetime2 NOT NULL,
        [UpdatedAt] datetime2 NOT NULL,
        CONSTRAINT [PK_LessonPhrases] PRIMARY KEY ([Id]),
        CONSTRAINT [FK_LessonPhrases_CourseLessons_LessonId] FOREIGN KEY ([LessonId]) REFERENCES [App].[CourseLessons] ([Id]) ON DELETE CASCADE
    );
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261229190000_AddCourses'
)
BEGIN
    CREATE TABLE [App].[LessonProgress] (
        [Id] uniqueidentifier NOT NULL,
        [UserId] uniqueidentifier NOT NULL,
        [LessonId] uniqueidentifier NOT NULL,
        [PositionMs] int NOT NULL,
        [IsCompleted] bit NOT NULL,
        [CompletedAt] datetime2 NULL,
        [Notes] nvarchar(4000) NULL,
        [LastAccessedAt] datetime2 NOT NULL,
        [CreatedAt] datetime2 NOT NULL,
        [UpdatedAt] datetime2 NOT NULL,
        CONSTRAINT [PK_LessonProgress] PRIMARY KEY ([Id]),
        CONSTRAINT [FK_LessonProgress_CourseLessons_LessonId] FOREIGN KEY ([LessonId]) REFERENCES [App].[CourseLessons] ([Id]) ON DELETE CASCADE,
        CONSTRAINT [FK_LessonProgress_Users_UserId] FOREIGN KEY ([UserId]) REFERENCES [Core].[Users] ([Id]) ON DELETE CASCADE
    );
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261229190000_AddCourses'
)
BEGIN
    CREATE TABLE [App].[DrillAttempts] (
        [Id] uniqueidentifier NOT NULL,
        [UserId] uniqueidentifier NOT NULL,
        [PhraseId] uniqueidentifier NOT NULL,
        [WasOnTime] bit NOT NULL,
        [CreatedAt] datetime2 NOT NULL,
        [UpdatedAt] datetime2 NOT NULL,
        CONSTRAINT [PK_DrillAttempts] PRIMARY KEY ([Id]),
        CONSTRAINT [FK_DrillAttempts_LessonPhrases_PhraseId] FOREIGN KEY ([PhraseId]) REFERENCES [App].[LessonPhrases] ([Id]) ON DELETE CASCADE,
        CONSTRAINT [FK_DrillAttempts_Users_UserId] FOREIGN KEY ([UserId]) REFERENCES [Core].[Users] ([Id]) ON DELETE CASCADE
    );
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261229190000_AddCourses'
)
BEGIN
    EXEC(N'CREATE UNIQUE INDEX [IX_Cards_LessonPhraseId_DeckId] ON [App].[Cards] ([LessonPhraseId], [DeckId]) WHERE [LessonPhraseId] IS NOT NULL');
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261229190000_AddCourses'
)
BEGIN
    CREATE UNIQUE INDEX [IX_CourseLessons_UnitId_ExternalId] ON [App].[CourseLessons] ([UnitId], [ExternalId]);
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261229190000_AddCourses'
)
BEGIN
    CREATE INDEX [IX_Courses_DeckId] ON [App].[Courses] ([DeckId]);
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261229190000_AddCourses'
)
BEGIN
    CREATE UNIQUE INDEX [IX_Courses_UserId_ExternalId] ON [App].[Courses] ([UserId], [ExternalId]);
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261229190000_AddCourses'
)
BEGIN
    CREATE UNIQUE INDEX [IX_CourseUnits_CourseId_Number] ON [App].[CourseUnits] ([CourseId], [Number]);
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261229190000_AddCourses'
)
BEGIN
    CREATE INDEX [IX_DrillAttempts_PhraseId] ON [App].[DrillAttempts] ([PhraseId]);
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261229190000_AddCourses'
)
BEGIN
    CREATE INDEX [IX_DrillAttempts_UserId_PhraseId] ON [App].[DrillAttempts] ([UserId], [PhraseId]);
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261229190000_AddCourses'
)
BEGIN
    CREATE UNIQUE INDEX [IX_LessonAssets_LessonId_StoragePath] ON [App].[LessonAssets] ([LessonId], [StoragePath]);
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261229190000_AddCourses'
)
BEGIN
    CREATE UNIQUE INDEX [IX_LessonPhrases_LessonId_ExternalId] ON [App].[LessonPhrases] ([LessonId], [ExternalId]);
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261229190000_AddCourses'
)
BEGIN
    CREATE INDEX [IX_LessonProgress_LessonId] ON [App].[LessonProgress] ([LessonId]);
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261229190000_AddCourses'
)
BEGIN
    CREATE UNIQUE INDEX [IX_LessonProgress_UserId_LessonId] ON [App].[LessonProgress] ([UserId], [LessonId]);
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261229190000_AddCourses'
)
BEGIN
    ALTER TABLE [App].[Cards] ADD CONSTRAINT [FK_Cards_LessonPhrases_LessonPhraseId] FOREIGN KEY ([LessonPhraseId]) REFERENCES [App].[LessonPhrases] ([Id]) ON DELETE SET NULL;
END;

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20261229190000_AddCourses'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20261229190000_AddCourses', N'10.0.8');
END;

COMMIT;
GO
