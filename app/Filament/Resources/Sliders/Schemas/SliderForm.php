<?php

namespace App\Filament\Resources\Sliders\Schemas;

use Filament\Forms\Components\FileUpload;
use Filament\Forms\Components\TextInput;
use Filament\Schemas\Components\Section;
use Filament\Schemas\Schema;

class SliderForm
{
    public static function configure(Schema $schema): Schema
    {
        return $schema
            ->components([
                Section::make()
                    ->columnSpanFull()
                    ->schema([
                        FileUpload::make('image')
                            ->label('Slider Image')
                            ->image()
                            ->disk('public')
                            ->directory('sliders')
                            ->required(),

                        TextInput::make('link')
                            ->label('Link')
                            ->url(),
                    ]),
            ]);
    }
}