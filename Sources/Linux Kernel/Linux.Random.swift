#if os(Linux)

    public import Random

    extension Linux {

        public typealias Random = Random::Random
    }

#endif
