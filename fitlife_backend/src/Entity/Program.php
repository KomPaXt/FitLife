<?php

namespace App\Entity;

use Doctrine\Common\Collections\ArrayCollection;
use Doctrine\Common\Collections\Collection;
use Doctrine\ORM\Mapping as ORM;

#[ORM\Entity]
class Program
{
    #[ORM\Id]
    #[ORM\GeneratedValue]
    #[ORM\Column]
    private ?int $id = null;

    #[ORM\Column(length: 100)]
    private ?string $name = null;

    #[ORM\Column(length: 50)]
    private ?string $goalType = null;

    #[ORM\Column(length: 50)]
    private ?string $level = null;

    #[ORM\OneToMany(mappedBy: 'program', targetEntity: Exercise::class, cascade: ['persist', 'remove'])]
    private Collection $exercises;

    public function __construct()
    {
        $this->exercises = new ArrayCollection();
    }

    public function getId(): ?int { return $this->id; }

    public function getName(): ?string { return $this->name; }
    public function setName(string $name): static { $this->name = $name; return $this; }

    public function getGoalType(): ?string { return $this->goalType; }
    public function setGoalType(string $goalType): static { $this->goalType = $goalType; return $this; }

    public function getLevel(): ?string { return $this->level; }
    public function setLevel(string $level): static { $this->level = $level; return $this; }

    public function getExercises(): Collection { return $this->exercises; }

    public function addExercise(Exercise $exercise): static
    {
        if (!$this->exercises->contains($exercise)) {
            $this->exercises->add($exercise);
            $exercise->setProgram($this);
        }

        return $this;
    }

    public function removeExercise(Exercise $exercise): static
    {
        if ($this->exercises->removeElement($exercise)) {
            if ($exercise->getProgram() === $this) {
                $exercise->setProgram(null);
            }
        }

        return $this;
    }
}