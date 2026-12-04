import React, { useCallback, useEffect, useMemo, useState } from 'react';
import {
  Badge,
  Button,
  DataTable,
  Icon,
  MetricCard,
  PageHeader,
  Pagination,
  SearchInput,
  SelectInput,
  TableBody,
  TableHead,
  TableHeaderCell,
  TableRow,
} from '../../components/ui';
import {
  supabase,
  type ClassRow,
  type ProfileRow,
  type StudentRow,
} from '../../lib/supabase';

const PAGE_SIZE = 10;

interface LinkedChildInfo {
  linkId: string;
  studentId: string;
  studentName: string;
  rollNo: string;
  classLabel: string;
}

interface ParentWithChildren extends ProfileRow {
  children: LinkedChildInfo[];
}

export const AdminParentsPage: React.FC = () => {
  const [parents, setParents] = useState<ParentWithChildren[]>([]);
  const [allStudents, setAllStudents] = useState<
    Array<StudentRow & { classLabel: string }>
  >([]);
  const [loading, setLoading] = useState(true);
  const [busyKey, setBusyKey] = useState<string | null>(null);
  const [error, setError] = useState<string | null>(null);
  const [search, setSearch] = useState('');
  const [linkFilter, setLinkFilter] = useState('All parents');
  const [page, setPage] = useState(1);

  // Quick connect form state
  const [connectingParentId, setConnectingParentId] = useState<string | null>(
    null,
  );
  const [selectedStudentId, setSelectedStudentId] = useState('');

  const loadData = useCallback(async () => {
    setError(null);
    const [parentsRes, linksRes, studentsRes, classesRes] = await Promise.all([
      supabase
        .from('profiles')
        .select('*')
        .eq('role', 'parent')
        .order('full_name'),
      supabase.from('parent_students').select('id, parent_id, student_id'),
      supabase.from('students').select('*').order('full_name'),
      supabase.from('classes').select('*'),
    ]);

    if (parentsRes.error) setError(parentsRes.error.message);
    if (linksRes.error) setError(linksRes.error.message);
    if (studentsRes.error) setError(studentsRes.error.message);
    if (classesRes.error) setError(classesRes.error.message);

    const classMap = new Map<string, ClassRow>(
      ((classesRes.data ?? []) as ClassRow[]).map((c) => [c.id, c]),
    );

    const studentRows = (studentsRes.data ?? []) as StudentRow[];
    const studentWithClass = studentRows.map((s) => {
      const cls = classMap.get(s.class_id);
      return {
        ...s,
        classLabel: cls ? `${cls.name}-${cls.section}` : '—',
      };
    });
    setAllStudents(studentWithClass);

    const studentMap = new Map(studentWithClass.map((s) => [s.id, s]));

    const linksByParent = new Map<string, LinkedChildInfo[]>();
    for (const link of (linksRes.data ?? []) as Array<{
      id: string;
      parent_id: string;
      student_id: string;
    }>) {
      const student = studentMap.get(link.student_id);
      if (!student) continue;
      const list = linksByParent.get(link.parent_id) ?? [];
      list.push({
        linkId: link.id,
        studentId: student.id,
        studentName: student.full_name,
        rollNo: student.roll_no,
        classLabel: student.classLabel,
      });
      linksByParent.set(link.parent_id, list);
    }

    const parentRows = (parentsRes.data ?? []) as ProfileRow[];
    setParents(
      parentRows.map((p) => ({
        ...p,
        children: linksByParent.get(p.id) ?? [],
      })),
    );
    setLoading(false);
  }, []);

  useEffect(() => {
    loadData();
  }, [loadData]);

  const filteredParents = useMemo(() => {
    const q = search.trim().toLowerCase();
    return parents.filter((p) => {
      const matchesFilter =
        linkFilter === 'All parents' ||
        (linkFilter === 'With linked children' && p.children.length > 0) ||
        (linkFilter === 'No children linked' && p.children.length === 0);

      const matchesQuery =
        !q ||
        p.full_name.toLowerCase().includes(q) ||
        p.email.toLowerCase().includes(q) ||
        p.children.some(
          (c) =>
            c.studentName.toLowerCase().includes(q) ||
            c.rollNo.toLowerCase().includes(q) ||
            c.classLabel.toLowerCase().includes(q),
        );

      return matchesFilter && matchesQuery;
    });
  }, [parents, search, linkFilter]);

  const totalLinks = useMemo(
    () => parents.reduce((sum, p) => sum + p.children.length, 0),
    [parents],
  );
  const linkedParentCount = useMemo(
    () => parents.filter((p) => p.children.length > 0).length,
    [parents],
  );

  const totalPages = Math.max(1, Math.ceil(filteredParents.length / PAGE_SIZE));
  const currentPage = Math.min(page, totalPages);
  const paginatedParents = filteredParents.slice(
    (currentPage - 1) * PAGE_SIZE,
    currentPage * PAGE_SIZE,
  );

  const handleDisconnect = async (
    parent: ParentWithChildren,
    child: LinkedChildInfo,
  ) => {
    const confirmed = window.confirm(
      `Disconnect ${child.studentName} (Class ${child.classLabel}) from ${parent.full_name}?`,
    );
    if (!confirmed) return;

    setError(null);
    setBusyKey(child.linkId);
    const { error: delErr } = await supabase
      .from('parent_students')
      .delete()
      .eq('id', child.linkId);
    setBusyKey(null);

    if (delErr) {
      setError(delErr.message);
      return;
    }

    await loadData();
  };

  const handleConnect = async (parentId: string) => {
    if (!selectedStudentId) return;
    setError(null);
    setBusyKey(`connect-${parentId}`);

    const { error: insErr } = await supabase.from('parent_students').insert({
      parent_id: parentId,
      student_id: selectedStudentId,
    });
    setBusyKey(null);

    if (insErr) {
      setError(insErr.message);
      return;
    }

    setConnectingParentId(null);
    setSelectedStudentId('');
    await loadData();
  };

  return (
    <div>
      <PageHeader
        title="Parents"
        subtitle="See which parent is connected to which children and disconnect or link accounts."
      />

      {error && (
        <div className="mb-gutter-md rounded-md border border-light-error bg-light-error-container text-light-on-error-container px-gutter-md py-gutter-sm font-body text-body-md">
          {error}
        </div>
      )}

      <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-4 gap-gutter-md mb-gutter-lg">
        <MetricCard
          label="Total Parents"
          value={parents.length}
          icon="family_restroom"
          tone="primary"
        />
        <MetricCard
          label="Active Connections"
          value={totalLinks}
          icon="link"
          tone="lavender"
        />
        <MetricCard
          label="Parents Connected"
          value={linkedParentCount}
          icon="check_circle"
          tone="success"
        />
        <MetricCard
          label="Unlinked Parents"
          value={parents.length - linkedParentCount}
          icon="link_off"
          tone="warning"
        />
      </div>

      <div className="flex flex-col sm:flex-row gap-gutter-sm mb-gutter-md">
        <div className="flex-1">
          <SearchInput
            value={search}
            onChange={(e) => {
              setSearch(e.target.value);
              setPage(1);
            }}
            placeholder="Search by parent name, email, student, or roll no..."
            aria-label="Search parents and linked children"
          />
        </div>
        <div className="w-full sm:w-56">
          <SelectInput
            value={linkFilter}
            onChange={(e) => {
              setLinkFilter(e.target.value);
              setPage(1);
            }}
            aria-label="Filter by connection status"
          >
            <option>All parents</option>
            <option>With linked children</option>
            <option>No children linked</option>
          </SelectInput>
        </div>
      </div>

      <DataTable>
        <TableHead>
          <tr>
            <TableHeaderCell>Parent</TableHeaderCell>
            <TableHeaderCell>Status</TableHeaderCell>
            <TableHeaderCell>Connected Children</TableHeaderCell>
            <TableHeaderCell className="text-right">Manage</TableHeaderCell>
          </tr>
        </TableHead>
        <TableBody>
          {loading ? (
            <TableRow>
              <td
                colSpan={4}
                className="px-gutter-md py-gutter-lg text-center font-body text-body-md text-light-on-surface-variant dark:text-dark-on-surface-variant"
              >
                Loading parents and connections...
              </td>
            </TableRow>
          ) : paginatedParents.length === 0 ? (
            <TableRow>
              <td
                colSpan={4}
                className="px-gutter-md py-gutter-lg text-center font-body text-body-md text-light-on-surface-variant dark:text-dark-on-surface-variant"
              >
                No parents match the current filter.
              </td>
            </TableRow>
          ) : (
            paginatedParents.map((parent) => {
              const linkedIds = new Set(parent.children.map((c) => c.studentId));
              const availableStudents = allStudents.filter(
                (s) => !linkedIds.has(s.id),
              );
              const isConnecting = connectingParentId === parent.id;

              return (
                <TableRow key={parent.id}>
                  <td className="px-gutter-md py-gutter-sm align-top">
                    <div className="font-title text-title-md text-light-on-surface dark:text-dark-on-surface">
                      {parent.full_name}
                    </div>
                    <div className="font-body text-body-md text-light-on-surface-variant dark:text-dark-on-surface-variant">
                      {parent.email}
                    </div>
                  </td>
                  <td className="px-gutter-md py-gutter-sm align-top">
                    <Badge variant={parent.is_active ? 'success' : 'error'}>
                      {parent.is_active ? 'Active' : 'Inactive'}
                    </Badge>
                  </td>
                  <td className="px-gutter-md py-gutter-sm align-top">
                    {parent.children.length === 0 ? (
                      <span className="font-body text-body-md text-light-on-surface-variant dark:text-dark-on-surface-variant">
                        No children connected
                      </span>
                    ) : (
                      <div className="flex flex-col gap-gutter-xs">
                        {parent.children.map((child) => (
                          <div
                            key={child.linkId}
                            className="inline-flex items-center justify-between gap-gutter-sm rounded-md border border-light-outline-variant dark:border-dark-outline-variant bg-light-surface-container-low dark:bg-dark-surface-container px-gutter-sm py-1.5"
                          >
                            <div className="flex items-center gap-gutter-xs flex-wrap">
                              <span className="font-label text-label-md text-light-on-surface dark:text-dark-on-surface">
                                {child.studentName}
                              </span>
                              <Badge variant="primary">
                                Class {child.classLabel}
                              </Badge>
                              <span className="font-mono text-label-sm text-light-on-surface-variant dark:text-dark-on-surface-variant tabular-nums">
                                Roll {child.rollNo}
                              </span>
                            </div>
                            <button
                              type="button"
                              disabled={busyKey === child.linkId}
                              onClick={() => handleDisconnect(parent, child)}
                              className="inline-flex items-center gap-1 rounded px-2 py-1 font-label text-label-sm text-light-error hover:bg-light-error-container dark:text-dark-error dark:hover:bg-dark-error-container transition-colors disabled:opacity-50"
                              title={`Disconnect ${child.studentName}`}
                            >
                              <Icon name="link_off" className="text-[16px]" />
                              {busyKey === child.linkId
                                ? 'Removing...'
                                : 'Disconnect'}
                            </button>
                          </div>
                        ))}
                      </div>
                    )}

                    {isConnecting && (
                      <div className="mt-gutter-sm flex items-center gap-gutter-xs">
                        <div className="flex-1 min-w-[200px]">
                          <SelectInput
                            value={selectedStudentId}
                            onChange={(e) => setSelectedStudentId(e.target.value)}
                            aria-label="Select student to connect"
                          >
                            <option value="">Select a student...</option>
                            {availableStudents.map((s) => (
                              <option key={s.id} value={s.id}>
                                {s.full_name} (Class {s.classLabel} · Roll{' '}
                                {s.roll_no})
                              </option>
                            ))}
                          </SelectInput>
                        </div>
                        <Button
                          variant="primary"
                          disabled={
                            !selectedStudentId ||
                            busyKey === `connect-${parent.id}`
                          }
                          onClick={() => handleConnect(parent.id)}
                        >
                          Link
                        </Button>
                        <Button
                          variant="secondary"
                          onClick={() => {
                            setConnectingParentId(null);
                            setSelectedStudentId('');
                          }}
                        >
                          Cancel
                        </Button>
                      </div>
                    )}
                  </td>
                  <td className="px-gutter-md py-gutter-sm align-top text-right">
                    <Button
                      variant="secondary"
                      icon="person_add"
                      onClick={() => {
                        setConnectingParentId(
                          isConnecting ? null : parent.id,
                        );
                        setSelectedStudentId('');
                      }}
                    >
                      {isConnecting ? 'Close' : 'Connect Child'}
                    </Button>
                  </td>
                </TableRow>
              );
            })
          )}
        </TableBody>
      </DataTable>

      <Pagination
        currentPage={currentPage}
        totalPages={totalPages}
        totalItems={filteredParents.length}
        pageSize={PAGE_SIZE}
        onPageChange={setPage}
      />
    </div>
  );
};
