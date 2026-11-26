<?php

namespace App\Filament\Resources\Products\Schemas;

use Filament\Forms\Components\FileUpload;
use Filament\Forms\Components\RichEditor;
use Filament\Forms\Components\Select;
use Filament\Forms\Components\TextInput;
use Filament\Schemas\Components\Grid;
use Filament\Schemas\Components\Section;
use Filament\Schemas\Schema;

class ProductForm
{
    public static function configure(Schema $schema): Schema
    {
        return $schema
            ->components([
                Section::make()
                    ->columnSpanFull()
                    ->schema([
                        FileUpload::make('image')
                            ->label('Product Image')
                            ->placeholder('Product image')
                            ->image()
                            ->directory('products')
                            ->required(),

                        TextInput::make('title')
                            ->label('Product Title')
                            ->placeholder('Product title')
                            ->required(),

                        Grid::make(3)->schema([
                            Select::make('category_id')
                                ->label('Category')
                                ->relationship('category', 'name')
                                ->required(),

                            TextInput::make('price')
                                ->label('Price')
                                ->placeholder('Price')
                                ->numeric()
                                ->required(),

                            TextInput::make('weight')
                                ->label('Weight')
                                ->placeholder('Weight')
                                ->numeric()
                                ->required(),
                        ]),

                        RichEditor::make('description')
                            ->label('Description')
                            ->placeholder('Product description')
                            ->required(),
                    ]),
            ]);
    }
}