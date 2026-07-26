<template>
  <section class="tags-view">
    <header class="columns page-header">
      <div class="column is-12">
        <h1 class="title is-4">
          Tags
          <span v-if="tags.length" class="has-text-grey-light">({{ tags.length }})</span>
        </h1>
        <p class="has-text-grey is-size-7">
          Every tag found across subscribers (from <code>attribs.tags</code>) with the number of
          subscribers carrying each. Click through to view the matching subscribers.
        </p>
      </div>
    </header>

    <b-table :data="tags" :loading="loading" hoverable>
      <b-table-column field="tag" label="Tag" v-slot="props">
        <router-link :to="viewLink(props.row.tag)">{{ props.row.tag }}</router-link>
      </b-table-column>
      <b-table-column field="count" label="Subscribers" numeric width="160" v-slot="props">
        {{ $utils.niceNumber(props.row.count) }}
      </b-table-column>
      <b-table-column label="" width="120" cell-class="has-text-right" v-slot="props">
        <router-link :to="viewLink(props.row.tag)" aria-label="view subscribers">View →</router-link>
      </b-table-column>

      <template #empty>
        <div class="has-text-grey has-text-centered p-6">
          No tags yet. Tags show up here once subscribers carry them in
          <code>attribs.tags</code> — added via the admin tag chips, an import, or the public
          subscription form.
        </div>
      </template>
    </b-table>
  </section>
</template>

<script>
import Vue from 'vue';

export default Vue.extend({
  data() {
    return {
      tags: [],
      loading: false,
    };
  },

  methods: {
    loadTags() {
      this.loading = true;
      this.$api.getSubscriberTags().then((data) => {
        this.tags = Array.isArray(data) ? data : [];
        this.loading = false;
      }).catch(() => {
        this.loading = false;
      });
    },

    // Build a link to the subscribers page pre-filtered to this tag. Single quotes in the
    // tag name are doubled so the SQL expression stays valid and can't break out of the
    // string literal (tags from the public form are validated, but imported/admin tags are
    // free-form). Vue Router URL-encodes the query value.
    viewLink(tag) {
      const escaped = String(tag).replace(/'/g, "''");
      return {
        name: 'subscribers',
        query: { query: `subscribers.attribs->'tags' ? '${escaped}'` },
      };
    },
  },

  mounted() {
    this.loadTags();
  },
});
</script>
