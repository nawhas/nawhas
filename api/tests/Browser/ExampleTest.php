<?php

namespace Tests\Browser;

use Laravel\Dusk\Browser;
use Tests\DatabaseMigrations;
use Tests\DuskTestCase;

class ExampleTest extends DuskTestCase
{
    use DatabaseMigrations;

    public function testBasicExample(): void
    {
        $this->browse(function (Browser $browser) {
            $browser->visit('/')
                    ->assertSee('Explore the most advanced library of nawhas online.');
        });
    }
}
