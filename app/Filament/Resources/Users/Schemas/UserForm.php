<?php

namespace App\Filament\Resources\Users\Schemas;

use Filament\Forms\Components\TextInput;
use Filament\Schemas\Components\Section;
use Filament\Schemas\Schema;
use Illuminate\Support\Facades\Hash;

class UserForm
{
    public static function configure(Schema $schema): Schema
    {
        return $schema
            ->components([
                Section::make()
                    ->columnSpanFull()
                    ->schema([
                        // name
                        TextInput::make('name')
                            ->label('Name')
                            ->placeholder('Name')
                            ->required(),

                        // email
                        TextInput::make('email')
                            ->label('Email')
                            ->placeholder('Email')
                            ->email()
                            ->unique(ignoreRecord: true)
                            ->required(),

                        // password
                        TextInput::make('password')
                            ->label('Password')
                            ->placeholder('Password')
                            ->password()
                            ->revealable()
                            ->dehydrateStateUsing(fn ($state) => $state ? Hash::make($state) : null)
                            ->dehydrated(fn ($state) => filled($state)) // hanya mengubah password jika field diisi
                            ->required(fn (string $operation): bool => $operation === 'create'),
                    ]),
            ]);
    }
}